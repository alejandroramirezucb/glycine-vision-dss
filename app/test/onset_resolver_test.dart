import 'package:flutter_test/flutter_test.dart';
import 'package:glycine_vision_dss/domain/climate_data.dart';
import 'package:glycine_vision_dss/domain/disease_finding.dart';
import 'package:glycine_vision_dss/domain/onset_estimate.dart';
import 'package:glycine_vision_dss/domain/protocols.dart';
import 'package:glycine_vision_dss/infrastructure/onset_resolver.dart';

class _EstimadorFijo implements OnsetEstimator {
  String? clase;

  @override
  OnsetEstimate estimate({
    required String pathogenClass,
    required String severityLevel,
    ClimateData? climate,
  }) {
    clase = pathogenClass;
    return const OnsetEstimate(minDays: 3, maxDays: 7, explanation: 'x');
  }
}

const _roya = DiseaseFinding(
  pathogenClass: 'roya',
  coveragePct: 20,
  avgSeverityPct: 20,
  severityLevel: 'moderada',
  avgProbability: 0.9,
);

void main() {
  final hoy = DateTime(2026, 12, 10);

  test('sin hallazgos no estima aparicion', () {
    final resolver = OnsetResolver(_EstimadorFijo());
    expect(resolver.resolve(const [], null, null, now: hoy), isNull);
  });

  test('con fecha indicada usa los dias transcurridos', () {
    final resolver = OnsetResolver(_EstimadorFijo());
    final onset =
        resolver.resolve(const [_roya], null, DateTime(2026, 12, 4), now: hoy)!;
    expect(onset.minDays, 6);
    expect(onset.maxDays, 6);
    expect(onset.indicated, isTrue);
  });

  test('sin fecha delega en el estimador con el primer hallazgo', () {
    final estimador = _EstimadorFijo();
    final onset =
        OnsetResolver(estimador).resolve(const [_roya], null, null, now: hoy)!;
    expect(estimador.clase, 'roya');
    expect(onset.rangeLabel, '3-7 días');
  });
}
