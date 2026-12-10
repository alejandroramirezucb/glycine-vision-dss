import '../domain/climate_data.dart';
import 'climate_rules.dart';

class ClimateSeverityAdjuster {
  static const List<String> _severityOrder = [
    'minima',
    'leve',
    'moderada',
    'severa',
    'critica',
  ];

  String adjust(String baseSeverity, String diseaseKey, ClimateData? climate) {
    if (climate == null) return baseSeverity;
    final shift = climateEffect(diseaseKey, climate)?.levelShift ?? 0;
    final base = _severityOrder.indexOf(baseSeverity.toLowerCase());
    final shifted = (base + shift).clamp(0, _severityOrder.length - 1);
    return _severityOrder[shifted];
  }
}
