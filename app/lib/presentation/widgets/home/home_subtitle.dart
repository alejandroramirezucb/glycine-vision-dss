import 'package:flutter/material.dart';
import '../../theme.dart';

class HomeSubtitle extends StatelessWidget {
  final bool hasImage;

  const HomeSubtitle({super.key, required this.hasImage});

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: AppTheme.animNormal,
      child: Text(
        key: ValueKey(hasImage),
        hasImage
            ? 'Imagen lista para diagnosticar'
            : 'Sube o captura una hoja de soya',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: hasImage ? AppTheme.accentDark : AppTheme.textPrimary,
          letterSpacing: -0.2,
        ),
      ),
    );
  }
}
