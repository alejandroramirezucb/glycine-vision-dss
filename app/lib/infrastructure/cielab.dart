import 'dart:math' as math;

List<int> rgbToLab8(int r, int g, int b) {
  final rl = _lin(r / 255.0), gl = _lin(g / 255.0), bl = _lin(b / 255.0);
  final x = (0.4124 * rl + 0.3576 * gl + 0.1805 * bl) / 0.95047;
  final y = 0.2126 * rl + 0.7152 * gl + 0.0722 * bl;
  final z = (0.0193 * rl + 0.1192 * gl + 0.9505 * bl) / 1.08883;
  final fx = _f(x), fy = _f(y), fz = _f(z);
  final lStar = 116 * fy - 16;
  final aStar = 500 * (fx - fy);
  final bStar = 200 * (fy - fz);
  return [
    (lStar * 255 / 100).round().clamp(0, 255),
    (aStar + 128).round().clamp(0, 255),
    (bStar + 128).round().clamp(0, 255),
  ];
}

double _lin(double c) =>
    c <= 0.04045 ? c / 12.92 : math.pow((c + 0.055) / 1.055, 2.4).toDouble();
double _f(double t) =>
    t > 0.008856 ? math.pow(t, 1 / 3).toDouble() : 7.787 * t + 16 / 116;
