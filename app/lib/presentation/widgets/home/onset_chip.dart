import 'package:flutter/material.dart';
import '../../theme.dart';

class OnsetChip extends StatelessWidget {
  final DateTime? onsetDate;
  final ValueChanged<DateTime> onChanged;

  const OnsetChip(
      {super.key, required this.onsetDate, required this.onChanged});

  Future<void> _pick(BuildContext context) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: onsetDate ?? now,
      firstDate: now.subtract(const Duration(days: 180)),
      lastDate: now,
      helpText: '¿Cuándo aparecieron los síntomas?',
    );
    if (picked != null) onChanged(picked);
  }

  String get _value {
    final date = onsetDate;
    if (date == null) return 'Inicio síntomas';
    return '${date.day}/${date.month}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppTheme.radiusChip);
    return Material(
      color: AppTheme.bgCard,
      borderRadius: radius,
      child: InkWell(
        onTap: () => _pick(context),
        borderRadius: radius,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(color: AppTheme.border),
          ),
          child: Row(
            children: [
              const Icon(Icons.event_outlined,
                  size: 16, color: AppTheme.accent),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Inicio',
                    style: TextStyle(fontSize: 10, color: AppTheme.textMuted),
                  ),
                  Text(
                    _value,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.accentDark,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
