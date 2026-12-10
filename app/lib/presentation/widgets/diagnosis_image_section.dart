import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../domain/diagnose_result.dart';
import '../theme.dart';
import 'disease_legend.dart';
import 'image_preview.dart';
import 'seg_toggle.dart';
import 'segmentation_overlay.dart';

class DiagnosisImageSection extends StatefulWidget {
  final XFile? image;
  final DiagnoseResult result;

  const DiagnosisImageSection({
    super.key,
    required this.image,
    required this.result,
  });

  @override
  State<DiagnosisImageSection> createState() => _DiagnosisImageSectionState();
}

class _DiagnosisImageSectionState extends State<DiagnosisImageSection> {
  bool _showSeg = true;

  @override
  Widget build(BuildContext context) {
    final result = widget.result;
    final preview = ImagePreview(imageFile: widget.image, height: null);

    Widget overlay;
    if (result.hasSegmentation && _showSeg) {
      final aspect =
          result.imageHeight > 0 ? result.imageWidth / result.imageHeight : 1.0;
      overlay = SegmentationOverlay(
        rgbaMask: result.diseaseColoredMask!,
        imageChild: preview,
        aspectRatio: aspect,
      );
    } else {
      overlay = preview;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(AppTheme.radiusImg),
          child: Stack(
            children: [
              InteractiveViewer(
                minScale: 1.0,
                maxScale: 6.0,
                child: overlay,
              ),
              if (result.hasSegmentation)
                Positioned(
                  top: 8,
                  right: 8,
                  child: SegToggle(
                    active: _showSeg,
                    onToggle: () => setState(() => _showSeg = !_showSeg),
                  ),
                ),
            ],
          ),
        ),
        if (result.hasSegmentation &&
            _showSeg &&
            result.findings.isNotEmpty) ...[
          const SizedBox(height: 8),
          DiseaseLegend(findings: result.findings),
        ],
      ],
    );
  }
}
