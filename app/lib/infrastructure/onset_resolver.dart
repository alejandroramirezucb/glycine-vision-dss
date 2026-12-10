import '../domain/climate_data.dart';
import '../domain/disease_finding.dart';
import '../domain/onset_estimate.dart';
import '../domain/protocols.dart';

class OnsetResolver {
  final OnsetEstimator _estimator;

  const OnsetResolver(this._estimator);

  OnsetEstimate? resolve(
    List<DiseaseFinding> findings,
    ClimateData? climate,
    DateTime? onsetDate, {
    DateTime? now,
  }) {
    if (findings.isEmpty) return null;
    if (onsetDate != null) {
      final days =
          (now ?? DateTime.now()).difference(onsetDate).inDays.clamp(0, 999);
      return OnsetEstimate(
          minDays: days, maxDays: days, explanation: '', indicated: true);
    }
    final worst = findings.first;
    return _estimator.estimate(
      pathogenClass: worst.pathogenClass,
      severityLevel: worst.severityLevel,
      climate: climate,
    );
  }
}
