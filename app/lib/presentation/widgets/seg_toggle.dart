import 'package:flutter/material.dart';
import '../theme.dart';
import 'press_scale.dart';

class SegToggle extends StatelessWidget {
  final bool active;
  final VoidCallback onToggle;

  const SegToggle({super.key, required this.active, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    return PressScale(
      onTap: onToggle,
      pressedScale: 0.92,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(
          color: active
              ? AppTheme.accentDark.withValues(alpha: 0.88)
              : Colors.black54,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              active ? Icons.layers_rounded : Icons.layers_clear_rounded,
              color: Colors.white,
              size: 14,
            ),
            const SizedBox(width: 4),
            const Text(
              'SEG',
              style: TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
