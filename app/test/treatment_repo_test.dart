import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:glycine_vision_dss/domain/climate_data.dart';
import 'package:glycine_vision_dss/domain/disease_finding.dart';
import 'package:glycine_vision_dss/infrastructure/treatment_repo.dart';

DiseaseFinding _hallazgo(String clase, double cobertura, String nivel) =>
    DiseaseFinding(
      pathogenClass: clase,
      coveragePct: cobertura,
      avgSeverityPct: cobertura,
      severityLevel: nivel,
      avgProbability: 0.9,
    );

ClimateData _clima(
        {double temp = 22, double humedad = 60, double lluvia = 0}) =>
    ClimateData(
      tempC: temp,
      humidity: humedad,
      precipMm: lluvia,
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late JsonTreatmentRepository repo;
  final json =
      jsonDecode(File('assets/data/tratamientos.json').readAsStringSync())
          as Map<String, dynamic>;

  setUpAll(() async => repo = await JsonTreatmentRepository.load());

  test('arma la orientacion del nivel detectado desde el catalogo', () {
    final plan =
        repo.buildComposite(findings: [_hallazgo('roya', 20, 'moderada')]);
    final entrada = json['roya']['por_severidad']['moderada'];
    final prioridad = plan.priorities.single;
    expect(prioridad.pathogenClass, 'roya');
    expect(prioridad.severityLevel, 'moderada');
    expect(prioridad.actions.chemical, entrada['quimico']);
    expect(prioridad.actions.biological, entrada['biologico']);
    expect(prioridad.actions.preventive, entrada['preventivo']);
    expect(prioridad.actions.references, isNotEmpty);
    expect(plan.applicationWindow,
        json['_meta']['application_windows']['moderada']);
  });

  test('ignora hallazgos con menos de 5 % de cobertura', () {
    final plan =
        repo.buildComposite(findings: [_hallazgo('roya', 4, 'minima')]);
    expect(plan.isEmpty, isTrue);
  });

  test('ordena las prioridades de mayor a menor severidad', () {
    final plan = repo.buildComposite(findings: [
      _hallazgo('virales', 10, 'leve'),
      _hallazgo('fungicas', 50, 'severa'),
    ]);
    expect(
        plan.priorities.map((p) => p.pathogenClass), ['fungicas', 'virales']);
  });

  test('el clima favorable a la roya sube un nivel y lo explica', () {
    final plan = repo.buildComposite(
        findings: [_hallazgo('roya', 20, 'moderada')],
        climate: _clima(humedad: 90));
    final prioridad = plan.priorities.single;
    expect(prioridad.severityLevel, 'severa');
    expect(prioridad.rationale, contains('urgencia elevada por el clima'));
    expect(plan.climateGuidance, startsWith('Humedad 90%'));
  });

  test('sin condiciones extremas no da ajuste climatico', () {
    final plan = repo.buildComposite(
        findings: [_hallazgo('roya', 20, 'moderada')], climate: _clima());
    expect(plan.climateGuidance, isNull);
  });

  test('si el clima baja el nivel no habla de urgencia elevada', () {
    final plan = repo.buildComposite(
        findings: [_hallazgo('roya', 20, 'moderada')],
        climate: _clima(humedad: 40));
    final prioridad = plan.priorities.single;
    expect(prioridad.severityLevel, 'leve');
    expect(prioridad.rationale, isNot(contains('urgencia elevada')));
  });
}
