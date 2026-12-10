import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:glycine_vision_dss/infrastructure/severity_calculator.dart';
import 'package:image/image.dart' as img;

img.Image _hojaConNecrosis(int columnasNecrosis) {
  final image = img.Image(width: 256, height: 256);
  for (var y = 0; y < 256; y++) {
    for (var x = 0; x < 256; x++) {
      x < columnasNecrosis
          ? image.setPixelRgb(x, y, 120, 70, 30)
          : image.setPixelRgb(x, y, 40, 140, 40);
    }
  }
  return image;
}

Uint8List _hojaCompleta() => Uint8List(256 * 256)..fillRange(0, 256 * 256, 1);

void main() {
  const calculator = SeverityCalculator();

  test('la severidad es el porcentaje del area foliar con sintomas', () {
    final result = calculator.analyze(_hojaConNecrosis(64), _hojaCompleta());
    expect(result.percent, 25.0);
    expect(result.necrosisPct, 25.0);
    expect(result.level, 'moderada');
  });

  test('una hoja verde queda en nivel minimo', () {
    final result = calculator.analyze(_hojaConNecrosis(0), _hojaCompleta());
    expect(result.percent, 0.0);
    expect(result.level, 'minima');
  });

  test('los cortes de nivel son 5, 15, 35 y 60', () {
    final niveles = {
      20: 'leve',
      40: 'moderada',
      100: 'severa',
      160: 'critica',
    };
    niveles.forEach((columnas, nivel) {
      expect(
          calculator.analyze(_hojaConNecrosis(columnas), _hojaCompleta()).level,
          nivel);
    });
  });
}
