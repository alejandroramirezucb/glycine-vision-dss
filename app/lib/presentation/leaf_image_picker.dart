import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'theme.dart';

class LeafImagePicker {
  static const double _maxSide = 1920;

  final ImagePicker _picker;

  LeafImagePicker([ImagePicker? picker]) : _picker = picker ?? ImagePicker();

  Future<XFile?> fromGallery() => _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: _maxSide,
        maxHeight: _maxSide,
        imageQuality: 90,
      );

  Future<XFile?> fromCamera() async {
    final file = await _picker.pickImage(
      source: ImageSource.camera,
      maxWidth: _maxSide,
      maxHeight: _maxSide,
      imageQuality: 95,
    );
    if (file == null || kIsWeb) return file;
    return _crop(file.path);
  }

  Future<XFile?> _crop(String sourcePath) async {
    final cropped = await ImageCropper().cropImage(
      sourcePath: sourcePath,
      uiSettings: [
        AndroidUiSettings(
          toolbarTitle: 'Recortar hoja',
          toolbarColor: AppTheme.accentDark,
          toolbarWidgetColor: Colors.white,
          activeControlsWidgetColor: AppTheme.accent,
          lockAspectRatio: false,
          initAspectRatio: CropAspectRatioPreset.original,
        ),
      ],
    );
    return cropped == null ? null : XFile(cropped.path);
  }
}
