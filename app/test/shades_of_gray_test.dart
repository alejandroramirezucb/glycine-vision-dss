import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:glycine_vision_dss/infrastructure/shades_of_gray.dart';

Uint8List _imagen(int r, int g, int b, int pixeles) => Uint8List.fromList([
      for (var i = 0; i < pixeles; i++) ...[r, g, b]
    ]);

void main() {
  test('una imagen gris sigue gris', () {
    final out = shadesOfGray(_imagen(120, 120, 120, 16));
    expect(out.toSet().length, 1);
    expect(out.first, closeTo(120, 1));
  });

  test('las ganancias se recortan entre 0.6 y 1.6', () {
    final out = shadesOfGray(_imagen(200, 20, 100, 16));
    expect(out.sublist(0, 3), [120, 32, 106]);
  });
}
