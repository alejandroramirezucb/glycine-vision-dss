import 'package:flutter/material.dart';
import '../../state/app_state.dart';
import '../../theme.dart';
import 'placeholder_frame.dart';

class LoadingFrame extends StatelessWidget {
  final DiagnosisStep step;
  final VoidCallback? onCancel;

  const LoadingFrame({super.key, required this.step, this.onCancel});

  String get _label => switch (step) {
        DiagnosisStep.analyzing => 'Analizando imagen...',
        DiagnosisStep.classifying => 'Clasificando afección foliar...',
        DiagnosisStep.fetching => 'Obteniendo datos climáticos...',
        _ => 'Procesando...',
      };

  @override
  Widget build(BuildContext context) {
    return PlaceholderFrame(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(
              color: AppTheme.accent, strokeWidth: 2),
          const SizedBox(height: 14),
          AnimatedSwitcher(
            duration: AppTheme.animNormal,
            child: Text(
              key: ValueKey(step),
              _label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppTheme.textMuted,
                fontSize: 13,
                letterSpacing: -0.1,
              ),
            ),
          ),
          if (onCancel != null) ...[
            const SizedBox(height: 14),
            TextButton(
              onPressed: onCancel,
              child: const Text(
                'Cancelar',
                style: TextStyle(
                  color: AppTheme.textMuted,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
