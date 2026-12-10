import 'dart:math' as math;
import 'dart:typed_data';

const double _gainMin = 0.6;
const double _gainMax = 1.6;

Uint8List shadesOfGray(Uint8List rgb) {
  var sr = 0.0, sg = 0.0, sb = 0.0;
  final pixels = rgb.length ~/ 3;
  for (var i = 0; i < rgb.length; i += 3) {
    final r = rgb[i].toDouble(),
        g = rgb[i + 1].toDouble(),
        b = rgb[i + 2].toDouble();
    sr += r * r * r * r * r * r;
    sg += g * g * g * g * g * g;
    sb += b * b * b * b * b * b;
  }
  final ir = _pow6root(sr / pixels);
  final ig = _pow6root(sg / pixels);
  final ib = _pow6root(sb / pixels);
  final gray = (ir + ig + ib) / 3;
  final kr = (gray / (ir + 1e-6)).clamp(_gainMin, _gainMax);
  final kg = (gray / (ig + 1e-6)).clamp(_gainMin, _gainMax);
  final kb = (gray / (ib + 1e-6)).clamp(_gainMin, _gainMax);
  final out = Uint8List(rgb.length);
  for (var i = 0; i < rgb.length; i += 3) {
    out[i] = (rgb[i] * kr).clamp(0, 255).toInt();
    out[i + 1] = (rgb[i + 1] * kg).clamp(0, 255).toInt();
    out[i + 2] = (rgb[i + 2] * kb).clamp(0, 255).toInt();
  }
  return out;
}

double _pow6root(double v) => v <= 0 ? 0 : math.pow(v, 1.0 / 6.0).toDouble();
