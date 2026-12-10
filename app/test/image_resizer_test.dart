import 'package:flutter_test/flutter_test.dart';
import 'package:glycine_vision_dss/infrastructure/image_resizer.dart';
import 'package:image/image.dart' as img;

void main() {
  test('reduce el lado mayor al maximo conservando la proporcion', () {
    final resized = fitWithin(img.Image(width: 800, height: 400), 400);
    expect(resized.width, 400);
    expect(resized.height, 200);
  });

  test('no agranda una imagen que ya cabe', () {
    final image = img.Image(width: 300, height: 200);
    expect(identical(fitWithin(image, 400), image), isTrue);
  });
}
