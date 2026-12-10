import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../domain/treatment.dart';
import '../../../domain/treatment_plan.dart';
import '../../theme.dart';

class SourcesBlock extends StatelessWidget {
  final List<TreatmentPriority> priorities;

  const SourcesBlock({super.key, required this.priorities});

  List<Reference> get _uniqueSources {
    final seen = <String>{};
    return [
      for (final p in priorities)
        for (final ref in p.actions.references)
          if (seen.add(ref.url)) ref,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final sources = _uniqueSources;
    if (sources.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Fuentes',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: AppTheme.textMuted,
            ),
          ),
          const SizedBox(height: 4),
          for (final source in sources) _SourceLink(source: source),
        ],
      ),
    );
  }
}

class _SourceLink extends StatelessWidget {
  final Reference source;

  const _SourceLink({required this.source});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => launchUrl(
        Uri.parse(source.url),
        mode: LaunchMode.externalApplication,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Text(
          '• ${source.text}',
          style: const TextStyle(
            fontSize: 10,
            color: AppTheme.accent,
            decoration: TextDecoration.underline,
          ),
        ),
      ),
    );
  }
}
