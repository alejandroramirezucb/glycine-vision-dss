import 'dart:typed_data';
import 'climate_data.dart';
import 'disease_finding.dart';
import 'onset_estimate.dart';
import 'treatment_plan.dart';

class DiagnoseResult {
  final List<DiseaseFinding> findings;
  final int imageWidth;
  final int imageHeight;
  final ClimateData? climate;
  final OnsetEstimate? onset;
  final TreatmentPlan treatmentPlan;
  final Uint8List? diseaseColoredMask;

  const DiagnoseResult({
    required this.findings,
    required this.imageWidth,
    required this.imageHeight,
    required this.climate,
    required this.onset,
    required this.treatmentPlan,
    this.diseaseColoredMask,
  });

  bool get isHealthy => findings.isEmpty;
  bool get hasSegmentation => diseaseColoredMask != null;
}
