import 'dart:typed_data';
import '../domain/active_disease.dart';
import '../domain/disease_finding.dart';
import 'disease_colorizer.dart';
import 'score_reader.dart';
import 'severity_calculator.dart';

class LeafAnalysis {
  final List<DiseaseFinding> findings;
  final Uint8List? coloredMask;

  const LeafAnalysis._(this.findings, this.coloredMask);

  factory LeafAnalysis.healthy(Uint8List? leaf256) => LeafAnalysis._(
        const [],
        leaf256 == null ? null : DiseaseColorizer.build(leaf256, const []),
      );

  factory LeafAnalysis.diseased(LabelScore? detected, SeverityResult severity) {
    if (detected == null) {
      return LeafAnalysis._(
          const [], DiseaseColorizer.build(severity.mask3, const []));
    }
    final active = ActiveDisease(
      pathogenClass: detected.label,
      probability: detected.score,
    );
    final finding = DiseaseFinding(
      pathogenClass: detected.label,
      coveragePct: severity.percent,
      avgSeverityPct: severity.percent,
      severityLevel: severity.level,
      avgProbability: detected.score,
    );
    return LeafAnalysis._(
        [finding], DiseaseColorizer.build(severity.mask3, [active]));
  }
}
