import 'dart:typed_data';
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';
import 'leaf_components.dart';
import 'shades_of_gray.dart';

class TfliteSegmenter {
  static const int _maskSize = 256;

  final Interpreter _interp;
  final bool _isQuantized;

  TfliteSegmenter._(this._interp, this._isQuantized);

  static Future<TfliteSegmenter> load({required String modelAsset}) async {
    final opts = InterpreterOptions()..threads = 4;
    final interp = await Interpreter.fromAsset(modelAsset, options: opts);
    final isQ = interp.getInputTensor(0).type == TensorType.uint8;
    return TfliteSegmenter._(interp, isQ);
  }

  Uint8List segmentLeaf(img.Image source) {
    final resized = img.copyResize(source, width: _maskSize, height: _maskSize);
    final src = shadesOfGray(resized.getBytes(order: img.ChannelOrder.rgb));
    final n = _maskSize * _maskSize;
    final channels = _interp.getOutputTensor(0).shape.last;

    if (_isQuantized) {
      _interp.getInputTensor(0).data.buffer.asUint8List().setAll(0, src);
      _interp.invoke();
      final out = _interp.getOutputTensor(0).data.buffer.asUint8List();
      return largestComponent(
          _leafArgmax(out, n, channels, (i) => out[i].toDouble()));
    }

    final inputFlat = Float32List(n * 3);
    for (var i = 0; i < src.length; i++) inputFlat[i] = src[i].toDouble();
    _interp.getInputTensor(0).data.buffer.asFloat32List().setAll(0, inputFlat);
    _interp.invoke();
    final out = _interp.getOutputTensor(0).data.buffer.asFloat32List();
    return largestComponent(_leafArgmax(out, n, channels, (i) => out[i]));
  }

  img.Image normalize(img.Image source) {
    final src = shadesOfGray(source.getBytes(order: img.ChannelOrder.rgb));
    final out = img.Image(width: source.width, height: source.height);
    var k = 0;
    for (var y = 0; y < source.height; y++) {
      for (var x = 0; x < source.width; x++) {
        out.setPixelRgb(x, y, src[k], src[k + 1], src[k + 2]);
        k += 3;
      }
    }
    return out;
  }

  img.Image applyMask(img.Image source, Uint8List leaf256) {
    final w = source.width;
    final h = source.height;
    final out = img.Image(width: w, height: h);
    final scaleX = _maskSize / w;
    final scaleY = _maskSize / h;
    for (var y = 0; y < h; y++) {
      for (var x = 0; x < w; x++) {
        final mx = (x * scaleX).round().clamp(0, _maskSize - 1);
        final my = (y * scaleY).round().clamp(0, _maskSize - 1);
        if (leaf256[my * _maskSize + mx] == 0)
          out.setPixelRgba(x, y, 0, 0, 0, 255);
        else
          out.setPixel(x, y, source.getPixel(x, y));
      }
    }
    return out;
  }

  Uint8List _leafArgmax(
      List flat, int n, int channels, double Function(int) at) {
    final mask = Uint8List(n);
    for (var i = 0; i < n; i++) {
      var best = 0;
      var bestVal = at(i * channels);
      for (var c = 1; c < channels; c++) {
        final v = at(i * channels + c);
        if (v > bestVal) {
          bestVal = v;
          best = c;
        }
      }
      mask[i] = best == 1 ? 1 : 0;
    }
    return mask;
  }
}
