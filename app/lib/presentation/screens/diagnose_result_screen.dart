import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/action_button.dart';
import '../widgets/diagnosis_image_section.dart';
import '../widgets/disease_finding_card.dart';
import '../widgets/healthy_banner.dart';
import '../widgets/staggered_card.dart';

class DiagnoseResultScreen extends StatelessWidget {
  const DiagnoseResultScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final result = state.diagnoseResult;
    if (result == null) {
      return const Center(child: Text('Sin resultado de diagnóstico'));
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 12),
        const Text(
          'Diagnóstico',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppTheme.accentDark,
          ),
        ),
        const SizedBox(height: 10),
        DiagnosisImageSection(image: state.currentImage, result: result),
        const SizedBox(height: 12),
        if (result.isHealthy)
          const HealthyBanner()
        else ...[
          for (var i = 0; i < result.findings.length; i++) ...[
            StaggeredCard(
              index: i,
              child: DiseaseFindingCard(finding: result.findings[i]),
            ),
            const SizedBox(height: 10),
          ],
          const SizedBox(height: 28),
          ActionButton(
            onPressed: () => state.push(Screen.treatment),
            icon: Icons.medical_services_outlined,
            label: 'Ver tratamiento',
            color: AppTheme.accentDark,
          ),
          const SizedBox(height: 24),
        ],
      ],
    );
  }
}
