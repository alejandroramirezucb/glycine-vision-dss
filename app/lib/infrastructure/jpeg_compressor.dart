import 'dart:typed_data';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'image_resizer.dart';

class CompressedImage {
  final Uint8List bytes;
  final int width;
  final int height;

  const CompressedImage(this.bytes, this.width, this.height);
}

Future<CompressedImage> compressToJpeg(
    XFile file, int maxSide, int quality) async {
  final raw = await file.readAsBytes();
  final decoded = img.decodeImage(raw);
  if (decoded == null) return CompressedImage(Uint8List.fromList(raw), 0, 0);
  final image = fitWithin(decoded, maxSide);
  final bytes = Uint8List.fromList(img.encodeJpg(image, quality: quality));
  return CompressedImage(bytes, image.width, image.height);
}
