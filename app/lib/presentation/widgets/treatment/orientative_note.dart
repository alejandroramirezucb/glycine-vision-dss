import 'package:flutter/material.dart';
import '../../theme.dart';

class OrientativeNote extends StatelessWidget {
  static const String _text =
      'Orientación de manejo, no una prescripción. La selección del producto, '
      'su dosis y el intervalo entre aplicaciones corresponden al profesional '
      'responsable y deben verificarse contra la etiqueta vigente y el registro del SENASAG.';

  const OrientativeNote({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: AppTheme.textMuted.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(10),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, size: 14, color: AppTheme.textMuted),
          SizedBox(width: 6),
          Expanded(
            child: Text(
              _text,
              style: TextStyle(
                fontSize: 11,
                color: AppTheme.textMuted,
                height: 1.3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
