import 'package:flutter/material.dart';
import '../../../domain/treatment_plan.dart';
import '../../label_names.dart';
import '../../pathogen_colors.dart';
import '../../theme.dart';
import 'action_section.dart';

class PriorityBlock extends StatelessWidget {
  static const _labels = ['ACCIÓN INMEDIATA', 'SECUNDARIO', 'COMPLEMENTARIO'];
  static const _icons = [
    Icons.warning_amber_rounded,
    Icons.flag_outlined,
    Icons.spa_outlined,
  ];

  final TreatmentPriority priority;
  final int index;

  const PriorityBlock({super.key, required this.priority, required this.index});

  @override
  Widget build(BuildContext context) {
    final accent = pathogenColor(priority.pathogenClass);
    final tag = index < _labels.length ? _labels[index] : 'ADICIONAL';
    final icon = index < _icons.length ? _icons[index] : Icons.circle_outlined;
    final actions = priority.actions;
    return Container(
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: accent.withValues(alpha: 0.3)),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: accent),
              const SizedBox(width: 6),
              Text(
                '$tag · ${severityToEs(priority.severityLevel)}',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: accent,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            labelToEs(priority.pathogenClass),
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: AppTheme.accentDark,
            ),
          ),
          Text(
            priority.rationale,
            style: const TextStyle(fontSize: 11, color: AppTheme.textMuted),
          ),
          const SizedBox(height: 8),
          ActionSection(title: 'Químico', text: actions.chemical),
          ActionSection(title: 'Cultural', text: actions.cultural),
          ActionSection(title: 'Biológico', text: actions.biological),
          ActionSection(title: 'Preventivo', text: actions.preventive),
        ],
      ),
    );
  }
}
