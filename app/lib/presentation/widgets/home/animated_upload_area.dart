import 'package:flutter/material.dart';
import '../../state/app_state.dart';
import '../../theme.dart';
import 'upload_area.dart';

class AnimatedUploadArea extends StatelessWidget {
  final AppState state;

  const AnimatedUploadArea({super.key, required this.state});

  String get _key => state.isLoading
      ? 'loading:${state.diagnosisStep.name}'
      : state.currentImage?.path ?? 'empty';

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: AppTheme.animNormal,
      switchInCurve: AppTheme.easeOutCurve,
      switchOutCurve: Curves.easeIn,
      transitionBuilder: (child, anim) => FadeTransition(
        opacity: anim,
        child: ScaleTransition(
          scale: Tween(begin: 0.96, end: 1.0).animate(anim),
          child: child,
        ),
      ),
      child: UploadArea(
        key: ValueKey(_key),
        imageFile: state.currentImage,
        isLoading: state.isLoading,
        step: state.diagnosisStep,
        onCancel: state.isLoading ? state.cancelDiagnosis : null,
      ),
    );
  }
}
