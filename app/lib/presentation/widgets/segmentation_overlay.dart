import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';

class SegmentationOverlay extends StatefulWidget {
  final Uint8List rgbaMask;
  final Widget imageChild;
  final double aspectRatio;

  const SegmentationOverlay({
    super.key,
    required this.rgbaMask,
    required this.imageChild,
    this.aspectRatio = 1.0,
  });

  @override
  State<SegmentationOverlay> createState() => _SegmentationOverlayState();
}

class _SegmentationOverlayState extends State<SegmentationOverlay> {
  static const int _maskSize = 256;

  ui.Image? _maskImage;

  @override
  void initState() {
    super.initState();
    _buildMaskImage(widget.rgbaMask);
  }

  @override
  void didUpdateWidget(SegmentationOverlay old) {
    super.didUpdateWidget(old);
    if (!identical(widget.rgbaMask, old.rgbaMask)) {
      _buildMaskImage(widget.rgbaMask);
    }
  }

  @override
  void dispose() {
    _maskImage?.dispose();
    super.dispose();
  }

  void _buildMaskImage(Uint8List rgba) {
    ui.decodeImageFromPixels(
      rgba,
      _maskSize,
      _maskSize,
      ui.PixelFormat.rgba8888,
      (img) {
        if (!mounted) {
          img.dispose();
          return;
        }
        setState(() {
          _maskImage?.dispose();
          _maskImage = img;
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final mask = _maskImage;
    return AspectRatio(
      aspectRatio: widget.aspectRatio > 0 ? widget.aspectRatio : 1.0,
      child: Stack(
        fit: StackFit.expand,
        children: [
          widget.imageChild,
          if (mask != null)
            IgnorePointer(
              child: RawImage(
                image: mask,
                fit: BoxFit.fill,
                filterQuality: FilterQuality.none,
              ),
            ),
        ],
      ),
    );
  }
}
