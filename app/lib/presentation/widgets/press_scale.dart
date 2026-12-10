import 'package:flutter/material.dart';
import '../theme.dart';

class PressScale extends StatefulWidget {
  final VoidCallback? onTap;
  final double pressedScale;
  final Widget child;

  const PressScale({
    super.key,
    required this.onTap,
    required this.child,
    this.pressedScale = 0.97,
  });

  @override
  State<PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<PressScale> {
  bool _pressed = false;

  void _set(bool value) => setState(() => _pressed = value);

  @override
  Widget build(BuildContext context) {
    final onTap = widget.onTap;
    return GestureDetector(
      onTapDown: onTap == null ? null : (_) => _set(true),
      onTapUp: onTap == null
          ? null
          : (_) {
              _set(false);
              onTap();
            },
      onTapCancel: () => _set(false),
      child: AnimatedScale(
        scale: _pressed ? widget.pressedScale : 1.0,
        duration: AppTheme.animFast,
        curve: AppTheme.easeOutCurve,
        child: widget.child,
      ),
    );
  }
}
