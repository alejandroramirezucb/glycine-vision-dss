import 'dart:typed_data';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';
import 'quantization.dart';

class TfliteClassifier {
  static const List<String> _leafInputKeys = ['hoja', 'aislada', 'leaf'];

  final Interpreter _interpreter;
  final List<String> labels;

  TfliteClassifier._(this._interpreter, this.labels);

  static Future<TfliteClassifier> load({
    required String modelAsset,
    required String labelsAsset,
  }) async {
    final interpreter = await Interpreter.fromAsset(modelAsset,
        options: InterpreterOptions()..threads = 4);
    final text = await rootBundle.loadString(labelsAsset);
    final labels = text
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .map(_stripIndex)
        .toList();
    return TfliteClassifier._(interpreter, List.unmodifiable(labels));
  }

  static String _stripIndex(String label) {
    final parts = label.split(' ');
    return parts.length >= 2 && int.tryParse(parts[0]) != null
        ? parts.sublist(1).join(' ')
        : label;
  }

  List<double> runDual(img.Image original, img.Image isolated) {
    final inputs = _interpreter.getInputTensors();
    final quantized = inputs.first.type == TensorType.uint8;
    for (final tensor in inputs) {
      final isLeaf = _leafInputKeys.any(tensor.name.toLowerCase().contains);
      _fill(tensor, isLeaf ? isolated : original, quantized);
    }
    _interpreter.invoke();
    final out = _interpreter.getOutputTensor(0);
    final outSize = out.shape.skip(1).reduce((a, b) => a * b);
    final List<double> scores;
    if (quantized) {
      final quant = OutputQuantization.of(out);
      final bytes = out.data.buffer.asUint8List();
      scores = List.generate(outSize, (j) => quant(bytes[j]));
    } else {
      scores = out.data.buffer.asFloat32List().sublist(0, outSize);
    }
    return _expandBinary(scores);
  }

  void _fill(Tensor tensor, img.Image image, bool quantized) {
    final size = tensor.shape[1];
    final bytes = img
        .copyResize(image, width: size, height: size)
        .getBytes(order: img.ChannelOrder.rgb);
    if (quantized) {
      tensor.data.buffer.asUint8List().setAll(0, bytes);
    } else {
      final floats =
          Float32List.fromList([for (final b in bytes) b.toDouble()]);
      tensor.data.buffer.asFloat32List().setAll(0, floats);
    }
  }

  List<double> _expandBinary(List<double> scores) {
    if (scores.length == 1 && labels.length == 2) {
      return [1.0 - scores[0], scores[0]];
    }
    return scores;
  }
}
