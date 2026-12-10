import 'package:flutter/material.dart';
import '../../theme.dart';

class PlaceholderFrame extends StatelessWidget {
  final Widget child;

  const PlaceholderFrame({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppTheme.radiusImg),
        border: Border.all(
          color: AppTheme.accent.withValues(alpha: 0.35),
          width: 1.5,
          strokeAlign: BorderSide.strokeAlignInside,
        ),
        color: AppTheme.accent.withValues(alpha: 0.04),
      ),
      child: Center(child: child),
    );
  }
}
