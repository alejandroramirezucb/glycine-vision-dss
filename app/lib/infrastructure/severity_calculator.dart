import 'dart:typed_data';
import 'package:image/image.dart' as img;
import 'cielab.dart';
import 'leaf_components.dart';

class SeverityResult {
  final double percent;
  final String level;
  final Uint8List mask3;
  final double clorosisPct;
  final double necrosisPct;
  final double perforacionPct;

  const SeverityResult({
    required this.percent,
    required this.level,
    required this.mask3,
    required this.clorosisPct,
    required this.necrosisPct,
    required this.perforacionPct,
  });
}

class SeverityCalculator {
  static const int _size = 256;
  static const int _greenAMax = 123;
  static const int _chlorosisBMin = 150;
  static const int _chlorosisLMin = 110;
  static const int _necrosisLMax = 130;
  static const int _necrosisBMin = 130;
  static const int _soilAbTol = 14;
  static const int _soilLMin = 150;

  const SeverityCalculator();

  SeverityResult analyze(img.Image norm256, Uint8List leaf256) {
    final bytes = norm256.getBytes(order: img.ChannelOrder.rgb);
    final n = _size * _size;
    final symptomatic = Uint8List(n);
    final reachable = externalBackground(leaf256);
    var clorosis = 0, necrosis = 0, holes = 0, leafArea = 0;

    for (var i = 0; i < n; i++) {
      final lab = rgbToLab8(bytes[i * 3], bytes[i * 3 + 1], bytes[i * 3 + 2]);
      final l = lab[0], a = lab[1], b = lab[2];
      if (leaf256[i] == 1) {
        leafArea++;
        final green = a < _greenAMax;
        if (!green && b > _chlorosisBMin && l > _chlorosisLMin) {
          symptomatic[i] = 1;
          clorosis++;
        } else if (!green && l < _necrosisLMax && b > _necrosisBMin) {
          symptomatic[i] = 1;
          necrosis++;
        }
      } else if (reachable[i] == 0 &&
          (a - 128).abs() < _soilAbTol &&
          (b - 128).abs() < _soilAbTol + 6 &&
          l > _soilLMin) {
        symptomatic[i] = 1;
        holes++;
      }
    }

    var symptCount = 0;
    final mask3 = Uint8List(n);
    for (var i = 0; i < n; i++) {
      if (leaf256[i] == 1) mask3[i] = 1;
      if (symptomatic[i] == 1) {
        mask3[i] = 2;
        symptCount++;
      }
    }

    final expected = (leafArea + holes) == 0 ? 1 : (leafArea + holes);
    final pct = (symptCount / expected * 100).clamp(0.0, 100.0);
    return SeverityResult(
      percent: double.parse(pct.toStringAsFixed(1)),
      level: _levelFromPct(pct),
      mask3: mask3,
      clorosisPct: double.parse((clorosis / expected * 100).toStringAsFixed(1)),
      necrosisPct: double.parse((necrosis / expected * 100).toStringAsFixed(1)),
      perforacionPct: double.parse((holes / expected * 100).toStringAsFixed(1)),
    );
  }

  String _levelFromPct(double pct) {
    if (pct < 5) return 'minima';
    if (pct < 15) return 'leve';
    if (pct < 35) return 'moderada';
    if (pct < 60) return 'severa';
    return 'critica';
  }
}
