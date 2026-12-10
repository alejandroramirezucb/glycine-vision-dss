import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import '../domain/climate_data.dart';
import '../domain/diagnose_result.dart';
import '../domain/diagnoser.dart';
import '../domain/protocols.dart';
import 'classifier.dart';
import 'image_resizer.dart';
import 'leaf_analysis.dart';
import 'onset_resolver.dart';
import 'score_reader.dart';
import 'severity_calculator.dart';
import 'tflite_segmenter.dart';

class LocalDiagnoser implements Diagnoser {
  static const double _diseaseConfidence = 0.50;

  final TfliteClassifier _healthModel;
  final TfliteClassifier _diseaseModel;
  final TfliteSegmenter? _segmenter;
  final SeverityCalculator _severity;
  final TreatmentRepository _treatments;
  final ClimateRepository _climateRepo;
  final OnsetResolver _onset;
  final int maxImageSide;
  final double healthGate;

  LocalDiagnoser({
    required TfliteClassifier healthModel,
    required TfliteClassifier diseaseModel,
    required TreatmentRepository treatments,
    required ClimateRepository climateRepo,
    required OnsetEstimator onsetEstimator,
    TfliteSegmenter? segmenter,
    SeverityCalculator severity = const SeverityCalculator(),
    this.maxImageSide = 400,
    this.healthGate = 0.5,
  })  : _healthModel = healthModel,
        _diseaseModel = diseaseModel,
        _segmenter = segmenter,
        _severity = severity,
        _treatments = treatments,
        _climateRepo = climateRepo,
        _onset = OnsetResolver(onsetEstimator);

  @override
  Future<DiagnoseResult> diagnose(XFile image,
      {double? lat, double? lon, DateTime? onsetDate}) async {
    final decoded = img.decodeImage(await image.readAsBytes());
    if (decoded == null) throw Exception('Imagen inválida');
    final resized = fitWithin(decoded, maxImageSide);
    final analysis = await _analyze(resized);
    final climate = await _fetchClimate(lat, lon);
    return DiagnoseResult(
      findings: analysis.findings,
      imageWidth: resized.width,
      imageHeight: resized.height,
      climate: climate,
      onset: _onset.resolve(analysis.findings, climate, onsetDate),
      treatmentPlan: _treatments.buildComposite(
          findings: analysis.findings, climate: climate),
      diseaseColoredMask: analysis.coloredMask,
    );
  }

  Future<LeafAnalysis> _analyze(img.Image resized) async {
    final seg = _segmenter;
    if (seg == null) return LeafAnalysis.healthy(null);
    final leaf256 = seg.segmentLeaf(resized);
    final original = seg.normalize(resized);
    final isolated = seg.applyMask(original, leaf256);
    final pDiseased = probabilityDiseased(
        _healthModel.labels, _healthModel.runDual(original, isolated));
    if (pDiseased < healthGate) return LeafAnalysis.healthy(leaf256);
    await Future.delayed(Duration.zero);
    final detected = topLabel(_diseaseModel.labels,
        _diseaseModel.runDual(original, isolated), _diseaseConfidence);
    final norm256 = img.copyResize(original, width: 256, height: 256);
    return LeafAnalysis.diseased(detected, _severity.analyze(norm256, leaf256));
  }

  Future<ClimateData?> _fetchClimate(double? lat, double? lon) async {
    if (lat == null || lon == null) return null;
    try {
      return await _climateRepo.fetch(lat, lon);
    } catch (_) {
      return null;
    }
  }
}
