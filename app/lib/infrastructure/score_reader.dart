class LabelScore {
  final String label;
  final double score;

  const LabelScore(this.label, this.score);
}

double probabilityDiseased(List<String> labels, List<double> scores) {
  if (scores.isEmpty) return 0.0;
  final i = labels.indexWhere((l) => l.toLowerCase().contains('enferm'));
  return scores[i < 0 || i >= scores.length ? 0 : i];
}

LabelScore? topLabel(
    List<String> labels, List<double> scores, double minConfidence) {
  var bestIndex = -1;
  var bestScore = 0.0;
  for (var i = 0; i < scores.length && i < labels.length; i++) {
    if (scores[i] > bestScore) {
      bestScore = scores[i];
      bestIndex = i;
    }
  }
  if (bestIndex < 0 || bestScore < minConfidence) return null;
  return LabelScore(labels[bestIndex], bestScore);
}
