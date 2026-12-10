import '../domain/climate_data.dart';
import '../domain/onset_estimate.dart';
import '../domain/protocols.dart';
import '../domain/string_normalizer.dart';
import 'climate_rules.dart';

class OnsetEstimatorImpl implements OnsetEstimator {
  static const Map<String, Map<String, List<int>>> _table = {
    'roya': {
      'minima': [2, 5],
      'leve': [5, 10],
      'moderada': [10, 18],
      'severa': [18, 28],
      'critica': [28, 45],
    },
    'fungicas': {
      'minima': [3, 7],
      'leve': [7, 14],
      'moderada': [14, 21],
      'severa': [21, 35],
      'critica': [35, 55],
    },
    'bacterianas': {
      'minima': [2, 6],
      'leve': [6, 12],
      'moderada': [12, 20],
      'severa': [20, 30],
      'critica': [30, 45],
    },
    'virales': {
      'minima': [5, 10],
      'leve': [10, 18],
      'moderada': [18, 30],
      'severa': [30, 45],
      'critica': [45, 70],
    },
    'plagas_insectos': {
      'minima': [1, 3],
      'leve': [3, 7],
      'moderada': [7, 14],
      'severa': [14, 21],
      'critica': [21, 35],
    },
  };

  const OnsetEstimatorImpl();

  @override
  OnsetEstimate estimate({
    required String pathogenClass,
    required String severityLevel,
    ClimateData? climate,
  }) {
    final clase = normalizeKey(pathogenClass);
    final nivel = normalizeKey(severityLevel);
    final byClass = _table[clase];
    if (byClass == null) {
      return const OnsetEstimate(
          minDays: 0, maxDays: 0, explanation: 'Clase desconocida');
    }
    final base = byClass[nivel];
    if (base == null) {
      return const OnsetEstimate(
          minDays: 0, maxDays: 0, explanation: 'Nivel desconocido');
    }

    final minD = base[0];
    final maxD = base[1];

    if (climate == null) {
      return OnsetEstimate(
          minDays: minD,
          maxDays: maxD,
          explanation: '$minD-$maxD dias (sin clima)');
    }

    final effect = climateEffect(clase, climate);
    if (effect == null) {
      return OnsetEstimate(
          minDays: minD, maxDays: maxD, explanation: '$minD-$maxD dias');
    }
    final adjMin = (minD * effect.onsetFactor).round().clamp(1, 999);
    final adjMax = (maxD * effect.onsetFactor).round().clamp(adjMin + 1, 999);
    return OnsetEstimate(
        minDays: adjMin,
        maxDays: adjMax,
        explanation: '${effect.note} → $adjMin-$adjMax dias');
  }
}
