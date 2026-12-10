import 'package:image_picker/image_picker.dart';
import '../domain/diagnose_result.dart';
import '../domain/diagnoser.dart';

class DiagnoseUseCase {
  final Diagnoser _diagnoser;

  const DiagnoseUseCase(this._diagnoser);

  Future<DiagnoseResult> execute(
    XFile image, {
    double? lat,
    double? lon,
    DateTime? onsetDate,
  }) =>
      _diagnoser.diagnose(
        image,
        lat: lat,
        lon: lon,
        onsetDate: onsetDate,
      );
}
