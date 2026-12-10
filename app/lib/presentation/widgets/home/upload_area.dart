import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../state/app_state.dart';
import '../../theme.dart';
import '../image_preview.dart';
import 'loading_frame.dart';
import 'placeholder_frame.dart';

class UploadArea extends StatelessWidget {
  final XFile? imageFile;
  final bool isLoading;
  final DiagnosisStep step;
  final VoidCallback? onCancel;

  const UploadArea({
    super.key,
    required this.imageFile,
    required this.isLoading,
    required this.step,
    this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading) return LoadingFrame(step: step, onCancel: onCancel);
    final file = imageFile;
    if (file == null) return const PlaceholderFrame(child: _EmptyHint());
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppTheme.radiusImg),
      child: ImagePreview(imageFile: file, height: null),
    );
  }
}

class _EmptyHint extends StatelessWidget {
  const _EmptyHint();

  @override
  Widget build(BuildContext context) {
    return const Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.add_photo_alternate_outlined,
            size: 40, color: AppTheme.accent),
        SizedBox(height: 10),
        Text(
          'Selecciona una imagen\npara comenzar',
          textAlign: TextAlign.center,
          style:
              TextStyle(color: AppTheme.textMuted, fontSize: 13, height: 1.5),
        ),
      ],
    );
  }
}
