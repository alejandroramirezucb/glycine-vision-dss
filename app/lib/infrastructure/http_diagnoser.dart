import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import '../domain/climate_data.dart';
import '../domain/diagnose_result.dart';
import '../domain/diagnoser.dart';
import '../domain/disease_finding.dart';
import '../domain/protocols.dart';
import '../domain/active_disease.dart';
import 'disease_colorizer.dart';
import 'jpeg_compressor.dart';
import 'onset_resolver.dart';

class HttpDiagnoser implements Diagnoser {
  static const int _maxSide = 400;
  static const int _jpegQuality = 85;

  final String endpoint;
  final TreatmentRepository treatments;
  final OnsetEstimator onsetEstimator;

  const HttpDiagnoser({
    required this.endpoint,
    required this.treatments,
    required this.onsetEstimator,
  });

  @override
  Future<DiagnoseResult> diagnose(XFile image,
      {double? lat, double? lon, DateTime? onsetDate}) async {
    final compressed = await compressToJpeg(image, _maxSide, _jpegQuality);

    final request = http.MultipartRequest('POST', Uri.parse(endpoint))
      ..files.add(http.MultipartFile.fromBytes(
        'image',
        compressed.bytes,
        filename: 'image.jpg',
      ));
    if (lat != null) request.fields['lat'] = lat.toString();
    if (lon != null) request.fields['lon'] = lon.toString();

    final streamed = await request.send();
    final body = await streamed.stream.bytesToString();
    if (streamed.statusCode != 200) {
      throw Exception('Servidor: ${streamed.statusCode} $body');
    }
    final json = jsonDecode(body) as Map<String, dynamic>;
    return _parseResult(json, compressed.width, compressed.height, onsetDate);
  }

  DiagnoseResult _parseResult(
      Map<String, dynamic> json, int width, int height, DateTime? onsetDate) {
    final findings = (json['enfermedades_detectadas'] as List? ?? [])
        .map((e) => DiseaseFinding.fromJson(e as Map<String, dynamic>))
        .toList();
    final climateRaw = json['climate'] as Map<String, dynamic>?;
    final climate =
        climateRaw == null ? null : ClimateData.fromJson(climateRaw);
    final segB64 = json['seg_mask'] as String?;
    final onset =
        OnsetResolver(onsetEstimator).resolve(findings, climate, onsetDate);
    final plan =
        treatments.buildComposite(findings: findings, climate: climate);

    return DiagnoseResult(
      findings: findings,
      imageWidth: width,
      imageHeight: height,
      climate: climate,
      onset: onset,
      treatmentPlan: plan,
      diseaseColoredMask: segB64 == null ? null : _colorMask(segB64, findings),
    );
  }

  Uint8List _colorMask(String segB64, List<DiseaseFinding> findings) {
    final actives = findings
        .map((f) => ActiveDisease(
              pathogenClass: f.pathogenClass,
              probability: f.avgProbability,
            ))
        .toList();
    return DiseaseColorizer.build(base64Decode(segB64), actives);
  }
}
