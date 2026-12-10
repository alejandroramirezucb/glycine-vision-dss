import 'package:flutter_test/flutter_test.dart';
import 'package:glycine_vision_dss/domain/climate_data.dart';
import 'package:glycine_vision_dss/infrastructure/onset_estimator_impl.dart';

ClimateData _clima({double temp = 22, double humedad = 60}) => ClimateData(
      tempC: temp,
      humidity: humedad,
      precipMm: 0,
    );

void main() {
  const estimator = OnsetEstimatorImpl();

  test('sin clima usa el rango de la tabla', () {
    final onset =
        estimator.estimate(pathogenClass: 'roya', severityLevel: 'moderada');
    expect((onset.minDays, onset.maxDays), (10, 18));
  });

  test('el clima favorable acorta el rango', () {
    final onset = estimator.estimate(
        pathogenClass: 'roya',
        severityLevel: 'moderada',
        climate: _clima(humedad: 90));
    expect((onset.minDays, onset.maxDays), (7, 13));
    expect(onset.explanation, contains('clima favorable'));
  });

  test('la humedad baja alarga el rango de la roya', () {
    final onset = estimator.estimate(
        pathogenClass: 'roya',
        severityLevel: 'moderada',
        climate: _clima(humedad: 40));
    expect((onset.minDays, onset.maxDays), (13, 23));
  });

  test('un clima neutro deja el rango igual', () {
    final onset = estimator.estimate(
        pathogenClass: 'virales', severityLevel: 'leve', climate: _clima());
    expect((onset.minDays, onset.maxDays), (10, 18));
  });
}
