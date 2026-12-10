import 'package:flutter_test/flutter_test.dart';
import 'package:glycine_vision_dss/infrastructure/score_reader.dart';

void main() {
  group('probabilityDiseased', () {
    test('con dos etiquetas toma la de la etiqueta enferma', () {
      expect(
          probabilityDiseased(['soya_sana', 'soya_enferma'], [0.3, 0.7]), 0.7);
    });

    test('con varias salidas toma la de la etiqueta enferma', () {
      final labels = ['soya_sana', 'otra', 'soya_enferma'];
      expect(probabilityDiseased(labels, [0.1, 0.2, 0.7]), 0.7);
    });

    test('sin puntajes devuelve cero', () {
      expect(probabilityDiseased(['soya_enferma'], []), 0.0);
    });
  });

  group('topLabel', () {
    const labels = ['bacterianas', 'fungicas', 'roya'];

    test('devuelve la categoria de mayor puntaje', () {
      final top = topLabel(labels, [0.1, 0.2, 0.7], 0.5)!;
      expect(top.label, 'roya');
      expect(top.score, 0.7);
    });

    test('descarta la prediccion bajo la confianza minima', () {
      expect(topLabel(labels, [0.3, 0.3, 0.4], 0.5), isNull);
    });
  });
}
