import 'package:flutter/material.dart';
import '../../domain/treatment_plan.dart';
import '../theme.dart';
import 'treatment/orientative_note.dart';
import 'treatment/priority_block.dart';
import 'treatment/sources_block.dart';
import 'treatment/titled_section.dart';

class CompositeTreatmentCard extends StatelessWidget {
  static const _bodyStyle =
      TextStyle(fontSize: 11, color: AppTheme.textPrimary, height: 1.4);

  final TreatmentPlan plan;
  final bool climateAvailable;

  const CompositeTreatmentCard({
    super.key,
    required this.plan,
    required this.climateAvailable,
  });

  @override
  Widget build(BuildContext context) {
    if (plan.isEmpty) return const SizedBox.shrink();
    final priorities = plan.priorities;
    return Container(
      width: double.infinity,
      decoration: AppTheme.cardDecoration(),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Plan de tratamiento',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppTheme.accentDark,
            ),
          ),
          if (plan.applicationWindow != null) ...[
            const SizedBox(height: 4),
            Text(
              'Ventana de aplicación: ${plan.applicationWindow}',
              style: const TextStyle(fontSize: 11, color: AppTheme.textMuted),
            ),
          ],
          const SizedBox(height: 12),
          for (var i = 0; i < priorities.length; i++) ...[
            PriorityBlock(priority: priorities[i], index: i),
            if (i < priorities.length - 1) const SizedBox(height: 12),
          ],
          if (plan.climateGuidance != null) ...[
            const Divider(height: 24, color: AppTheme.border),
            TitledSection(
              icon: Icons.cloud_outlined,
              title: 'Ajuste climático',
              child: Text(plan.climateGuidance!, style: _bodyStyle),
            ),
          ],
          if (plan.warnings.isNotEmpty) ...[
            const Divider(height: 24, color: AppTheme.border),
            TitledSection(
              icon: Icons.error_outline,
              title: 'Advertencias de compatibilidad',
              color: AppTheme.urgentCrit,
              child: Text(
                plan.warnings.map((w) => '• $w').join('\n'),
                style: _bodyStyle,
              ),
            ),
          ],
          SourcesBlock(priorities: priorities),
          const OrientativeNote(),
          if (!climateAvailable) ...[
            const SizedBox(height: 10),
            const Text(
              'Sin conexión a internet — para mayor precisión activa GPS y conéctate.',
              style: TextStyle(fontSize: 10, color: AppTheme.textMuted),
            ),
          ],
        ],
      ),
    );
  }
}
