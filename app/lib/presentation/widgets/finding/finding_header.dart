import 'package:flutter/material.dart';
import '../../label_names.dart';
import '../../theme.dart';

class FindingHeader extends StatelessWidget {
  final String label;
  final Color accent;
  final String severityLevel;

  const FindingHeader({
    super.key,
    required this.label,
    required this.accent,
    required this.severityLevel,
  });

  @override
  Widget build(BuildContext context) {
    final badgeColor = AppTheme.severityLevelColor(severityLevel);
    final isLightBadge = severityLevel.toLowerCase() == 'leve';
    return Row(
      children: [
        Container(
          width: 4,
          height: 22,
          decoration: BoxDecoration(
            color: accent,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: accent,
              letterSpacing: -0.2,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
          decoration: BoxDecoration(
            color: badgeColor,
            borderRadius: BorderRadius.circular(AppTheme.radiusBadge),
          ),
          child: Text(
            severityToEs(severityLevel).toUpperCase(),
            style: TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.w800,
              color: isLightBadge ? Colors.black87 : Colors.white,
              letterSpacing: 0.5,
            ),
          ),
        ),
      ],
    );
  }
}
