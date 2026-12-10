import 'package:flutter/material.dart';
import '../../theme.dart';
import '../action_button.dart';

class ImageSourceButtons extends StatelessWidget {
  final VoidCallback? onGallery;
  final VoidCallback? onCamera;

  const ImageSourceButtons({super.key, this.onGallery, this.onCamera});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: ActionButton(
            onPressed: onGallery,
            icon: Icons.photo_library_outlined,
            label: 'Galería',
            color: AppTheme.accent,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: ActionButton(
            onPressed: onCamera,
            icon: Icons.camera_alt_outlined,
            label: 'Cámara',
            color: AppTheme.accentLight,
          ),
        ),
      ],
    );
  }
}
