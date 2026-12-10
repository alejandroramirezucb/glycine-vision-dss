import 'package:flutter/material.dart';
import '../../theme.dart';

class ActionSection extends StatelessWidget {
  final String title;
  final String text;

  const ActionSection({super.key, required this.title, required this.text});

  @override
  Widget build(BuildContext context) {
    if (text.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppTheme.accentDark,
            ),
          ),
          const SizedBox(height: 2),
          SelectableText(
            text,
            style: const TextStyle(
              fontSize: 11,
              color: AppTheme.textPrimary,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}
