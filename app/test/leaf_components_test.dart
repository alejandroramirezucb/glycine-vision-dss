import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:glycine_vision_dss/infrastructure/leaf_components.dart';

Uint8List _mascara(List<(int, int, int)> cuadrados) {
  final mask = Uint8List(256 * 256);
  for (final (x0, y0, lado) in cuadrados) {
    for (var y = y0; y < y0 + lado; y++) {
      for (var x = x0; x < x0 + lado; x++) {
        mask[y * 256 + x] = 1;
      }
    }
  }
  return mask;
}

int _area(Uint8List mask, int x0, int y0, int lado) {
  var total = 0;
  for (var y = y0; y < y0 + lado; y++) {
    for (var x = x0; x < x0 + lado; x++) {
      total += mask[y * 256 + x];
    }
  }
  return total;
}

void main() {
  test('conserva la mayor y las de al menos 15 % de su area', () {
    final out = largestComponent(
        _mascara([(10, 10, 40), (100, 100, 20), (200, 200, 5)]));
    expect(_area(out, 10, 10, 40), 1600);
    expect(_area(out, 100, 100, 20), 400);
    expect(_area(out, 200, 200, 5), 0);
  });

  test('sin hoja devuelve la mascara vacia', () {
    expect(largestComponent(Uint8List(256 * 256)).every((v) => v == 0), isTrue);
  });
}
