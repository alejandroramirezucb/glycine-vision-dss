import 'dart:typed_data';

const int _size = 256;
const int _pixels = _size * _size;
const double _minShare = 0.15;

Uint8List largestComponent(Uint8List leaf) {
  final labels = Int32List(leaf.length);
  final queue = Int32List(leaf.length);
  var bestSize = 0;
  var bestLabel = 0;
  var current = 0;
  for (var start = 0; start < leaf.length; start++) {
    if (leaf[start] == 0 || labels[start] != 0) continue;
    current++;
    var head = 0, tail = 0, size = 0;
    queue[tail++] = start;
    labels[start] = current;
    while (head < tail) {
      final px = queue[head++];
      size++;
      for (final nx in _neighbors(px)) {
        if (leaf[nx] == 1 && labels[nx] == 0) {
          labels[nx] = current;
          queue[tail++] = nx;
        }
      }
    }
    if (size > bestSize) {
      bestSize = size;
      bestLabel = current;
    }
  }
  if (bestLabel == 0) return leaf;
  final threshold = (_minShare * bestSize).round();
  final out = Uint8List(leaf.length);
  final sizes = Int32List(current + 1);
  for (final l in labels) {
    if (l > 0) sizes[l]++;
  }
  for (var i = 0; i < leaf.length; i++) {
    final l = labels[i];
    if (l == bestLabel || (l > 0 && sizes[l] >= threshold)) out[i] = 1;
  }
  return out;
}

Uint8List externalBackground(Uint8List leaf) {
  final reachable = Uint8List(leaf.length);
  final queue = Int32List(leaf.length);
  var head = 0, tail = 0;
  void seed(int i) {
    if (leaf[i] == 0 && reachable[i] == 0) {
      reachable[i] = 1;
      queue[tail++] = i;
    }
  }

  for (var x = 0; x < _size; x++) {
    seed(x);
    seed((_size - 1) * _size + x);
  }
  for (var y = 0; y < _size; y++) {
    seed(y * _size);
    seed(y * _size + _size - 1);
  }
  while (head < tail) {
    final px = queue[head++];
    for (final nx in _neighbors(px)) {
      if (leaf[nx] == 0 && reachable[nx] == 0) {
        reachable[nx] = 1;
        queue[tail++] = nx;
      }
    }
  }
  return reachable;
}

Iterable<int> _neighbors(int px) sync* {
  final x = px % _size;
  if (x > 0) yield px - 1;
  if (x < _size - 1) yield px + 1;
  if (px >= _size) yield px - _size;
  if (px < _pixels - _size) yield px + _size;
}
