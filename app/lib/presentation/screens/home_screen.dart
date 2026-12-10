import 'dart:math';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../application/diagnose_use_case.dart';
import '../../infrastructure/device_location.dart';
import '../leaf_image_picker.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/error_banner.dart';
import '../widgets/action_button.dart';
import '../widgets/home/animated_upload_area.dart';
import '../widgets/home/home_subtitle.dart';
import '../widgets/home/image_source_buttons.dart';
import '../widgets/home/onset_chip.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _picker = LeafImagePicker();
  final _location = const DeviceLocation();
  DateTime? _onsetDate;

  Future<void> _select(Future<XFile?> pick) async {
    final file = await pick;
    if (file != null && mounted) context.read<AppState>().selectImage(file);
  }

  Future<void> _diagnose() async {
    final state = context.read<AppState>();
    final useCase = context.read<DiagnoseUseCase>();
    final image = state.currentImage;
    if (image == null) return;
    state.setError(null);
    state.setLoading(true);
    state.setDiagnosisStep(DiagnosisStep.analyzing);
    try {
      final coords = await _location.current();
      if (!mounted || state.isCancelled) return;
      state.setDiagnosisStep(DiagnosisStep.classifying);
      final result = await useCase.execute(image,
          lat: coords?.$1, lon: coords?.$2, onsetDate: _onsetDate);
      if (!mounted || state.isCancelled) return;
      state.setDiagnosisStep(DiagnosisStep.done);
      state.setDiagnoseResult(result);
      state.push(Screen.diagnoseResult);
    } catch (e) {
      if (mounted) state.setError('Error en el diagnóstico: $e');
    } finally {
      if (mounted) state.setLoading(false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final hasImage = state.currentImage != null;
    final idle = !state.isLoading;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 16),
        HomeSubtitle(hasImage: hasImage),
        const SizedBox(height: 14),
        Expanded(child: AnimatedUploadArea(state: state)),
        if (state.error != null) ...[
          const SizedBox(height: 10),
          ErrorBanner(
              message: state.error!, onRetry: hasImage ? _diagnose : null),
        ],
        const SizedBox(height: 14),
        ImageSourceButtons(
          onGallery: idle ? () => _select(_picker.fromGallery()) : null,
          onCamera: idle ? () => _select(_picker.fromCamera()) : null,
        ),
        if (hasImage && idle) ...[
          const SizedBox(height: 10),
          OnsetChip(
            onsetDate: _onsetDate,
            onChanged: (date) => setState(() => _onsetDate = date),
          ),
        ],
        const SizedBox(height: 10),
        ActionButton(
          onPressed: hasImage && idle ? _diagnose : null,
          icon: Icons.biotech_outlined,
          label: idle ? 'Diagnosticar' : 'Analizando...',
          color: AppTheme.accentDark,
          loading: !idle,
        ),
        SizedBox(height: max(24, MediaQuery.paddingOf(context).bottom + 8)),
      ],
    );
  }
}
