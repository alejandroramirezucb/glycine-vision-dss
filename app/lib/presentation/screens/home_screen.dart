import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../application/diagnose_use_case.dart';
import '../theme.dart';
import '../state/app_state.dart';
import '../widgets/error_banner.dart';
import '../widgets/image_preview.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _picker = ImagePicker();
  double _fieldAreaHa = 1.0;
  DateTime? _onsetDate;

  Future<void> _pickGallery() async {
    final file = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1920,
      maxHeight: 1920,
      imageQuality: 90,
    );
    if (file != null && mounted) context.read<AppState>().selectImage(file);
  }

  Future<void> _pickCamera() async {
    final file = await _picker.pickImage(
      source: ImageSource.camera,
      maxWidth: 1920,
      maxHeight: 1920,
      imageQuality: 95,
    );
    if (file == null) return;
    final result = kIsWeb ? file : await _crop(file.path);
    if (result != null && mounted) context.read<AppState>().selectImage(result);
  }

  Future<XFile?> _crop(String sourcePath) async {
    final cropped = await ImageCropper().cropImage(
      sourcePath: sourcePath,
      uiSettings: [
        AndroidUiSettings(
          toolbarTitle: 'Recortar hoja',
          toolbarColor: AppTheme.accentDark,
          toolbarWidgetColor: Colors.white,
          activeControlsWidgetColor: AppTheme.accent,
          lockAspectRatio: false,
          initAspectRatio: CropAspectRatioPreset.original,
        ),
      ],
    );
    return cropped == null ? null : XFile(cropped.path);
  }

  Future<void> _diagnose() async {
    final state = context.read<AppState>();
    if (state.currentImage == null) {
      state.setError('Selecciona o captura una imagen primero.');
      return;
    }
    state.setError(null);
    state.setLoading(true);
    state.setDiagnosisStep(DiagnosisStep.analyzing);
    try {
      final coords = await _resolveCoords();
      if (!mounted || state.isCancelled) return;

      state.setDiagnosisStep(DiagnosisStep.classifying);
      final useCase = context.read<DiagnoseUseCase>();
      final result = await useCase.execute(
        state.currentImage!,
        lat: coords?.$1,
        lon: coords?.$2,
        fieldAreaHa: _fieldAreaHa,
        onsetDate: _onsetDate,
      );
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

  Future<(double, double)?> _resolveCoords() async {
    try {
      final permission = await Geolocator.requestPermission();
      if (permission != LocationPermission.always &&
          permission != LocationPermission.whileInUse) return null;
      final position = await Geolocator.getCurrentPosition(
        locationSettings:
            const LocationSettings(timeLimit: Duration(seconds: 6)),
      );
      return (position.latitude, position.longitude);
    } catch (_) {
      return null;
    }
  }

  Future<void> _editArea() async {
    final controller = TextEditingController(text: _fieldAreaHa.toString());
    final value = await showDialog<double>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Área del cultivo'),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(suffixText: 'ha'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(
                ctx, double.tryParse(controller.text.replaceAll(',', '.'))),
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
    if (value != null && value > 0) setState(() => _fieldAreaHa = value);
  }

  Future<void> _pickOnset() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _onsetDate ?? now,
      firstDate: now.subtract(const Duration(days: 180)),
      lastDate: now,
      helpText: '¿Cuándo aparecieron los síntomas?',
    );
    if (picked != null) setState(() => _onsetDate = picked);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, state, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 16),
          _AnimatedSubtitle(hasImage: state.currentImage != null),
          const SizedBox(height: 14),
          Expanded(
            child: AnimatedSwitcher(
              duration: AppTheme.animNormal,
              switchInCurve: AppTheme.easeOutCurve,
              switchOutCurve: Curves.easeIn,
              transitionBuilder: (child, anim) => FadeTransition(
                opacity: anim,
                child: ScaleTransition(
                  scale: Tween(begin: 0.96, end: 1.0).animate(anim),
                  child: child,
                ),
              ),
              child: _UploadArea(
                key: ValueKey(state.isLoading
                    ? 'loading:${state.diagnosisStep.name}'
                    : state.currentImage?.path ?? 'empty'),
                imageFile: state.currentImage,
                isLoading: state.isLoading,
                step: state.diagnosisStep,
                onCancel: state.isLoading ? state.cancelDiagnosis : null,
              ),
            ),
          ),
          if (state.error != null) ...[
            const SizedBox(height: 10),
            ErrorBanner(
              message: state.error!,
              onRetry: state.currentImage != null ? _diagnose : null,
            ),
          ],
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _ActionButton(
                  onPressed: state.isLoading ? null : _pickGallery,
                  icon: Icons.photo_library_outlined,
                  label: 'Galería',
                  color: AppTheme.accent,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _ActionButton(
                  onPressed: state.isLoading ? null : _pickCamera,
                  icon: Icons.camera_alt_outlined,
                  label: 'Cámara',
                  color: AppTheme.accentLight,
                ),
              ),
            ],
          ),
          if (state.currentImage != null && !state.isLoading) ...[
            const SizedBox(height: 10),
            _OptionsRow(
              areaHa: _fieldAreaHa,
              onsetDate: _onsetDate,
              onEditArea: _editArea,
              onPickOnset: _pickOnset,
            ),
          ],
          const SizedBox(height: 10),
          _ActionButton(
            onPressed: state.currentImage != null && !state.isLoading
                ? _diagnose
                : null,
            icon: Icons.biotech_outlined,
            label: state.isLoading ? 'Analizando...' : 'Diagnosticar',
            color: AppTheme.accentDark,
            loading: state.isLoading,
          ),
          SizedBox(
            height: math.max(24.0, MediaQuery.of(context).padding.bottom + 8),
          ),
        ],
      ),
    );
  }
}

class _AnimatedSubtitle extends StatelessWidget {
  final bool hasImage;
  const _AnimatedSubtitle({required this.hasImage});

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: AppTheme.animNormal,
      child: Text(
        key: ValueKey(hasImage),
        hasImage
            ? 'Imagen lista para diagnosticar'
            : 'Sube o captura una hoja de soya',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: hasImage ? AppTheme.accentDark : AppTheme.textPrimary,
          letterSpacing: -0.2,
        ),
      ),
    );
  }
}

class _UploadArea extends StatelessWidget {
  final dynamic imageFile;
  final bool isLoading;
  final DiagnosisStep step;
  final VoidCallback? onCancel;

  const _UploadArea({
    super.key,
    required this.imageFile,
    required this.isLoading,
    required this.step,
    this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading) return _LoadingFrame(step: step, onCancel: onCancel);

    if (imageFile == null)
      return _PlaceholderFrame(
        child: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.add_photo_alternate_outlined,
                size: 40, color: AppTheme.accent),
            SizedBox(height: 10),
            Text(
              'Selecciona una imagen\npara comenzar',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppTheme.textMuted,
                fontSize: 13,
                height: 1.5,
              ),
            ),
          ],
        ),
      );

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppTheme.radiusImg),
      child: ImagePreview(imageFile: imageFile, height: null),
    );
  }
}

class _LoadingFrame extends StatelessWidget {
  final DiagnosisStep step;
  final VoidCallback? onCancel;

  const _LoadingFrame({required this.step, this.onCancel});

  String get _label => switch (step) {
        DiagnosisStep.analyzing => 'Analizando imagen...',
        DiagnosisStep.classifying => 'Clasificando afección foliar...',
        DiagnosisStep.fetching => 'Obteniendo datos climáticos...',
        _ => 'Procesando...',
      };

  @override
  Widget build(BuildContext context) {
    return _PlaceholderFrame(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(
              color: AppTheme.accent, strokeWidth: 2),
          const SizedBox(height: 14),
          AnimatedSwitcher(
            duration: AppTheme.animNormal,
            child: Text(
              key: ValueKey(step),
              _label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppTheme.textMuted,
                fontSize: 13,
                letterSpacing: -0.1,
              ),
            ),
          ),
          if (onCancel != null) ...[
            const SizedBox(height: 14),
            TextButton(
              onPressed: onCancel,
              child: const Text(
                'Cancelar',
                style: TextStyle(
                  color: AppTheme.textMuted,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _PlaceholderFrame extends StatelessWidget {
  final Widget child;
  const _PlaceholderFrame({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppTheme.radiusImg),
        border: Border.all(
          color: AppTheme.accent.withValues(alpha: 0.35),
          width: 1.5,
          strokeAlign: BorderSide.strokeAlignInside,
        ),
        color: AppTheme.accent.withValues(alpha: 0.04),
      ),
      child: Center(child: child),
    );
  }
}

class _OptionsRow extends StatelessWidget {
  final double areaHa;
  final DateTime? onsetDate;
  final VoidCallback onEditArea;
  final VoidCallback onPickOnset;

  const _OptionsRow({
    required this.areaHa,
    required this.onsetDate,
    required this.onEditArea,
    required this.onPickOnset,
  });

  String get _onsetLabel => onsetDate == null
      ? 'Inicio síntomas'
      : '${onsetDate!.day}/${onsetDate!.month}/${onsetDate!.year}';

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _OptionChip(
            icon: Icons.crop_square_outlined,
            label: 'Área',
            value: '${areaHa.toStringAsFixed(areaHa % 1 == 0 ? 0 : 1)} ha',
            onTap: onEditArea,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _OptionChip(
            icon: Icons.event_outlined,
            label: 'Inicio',
            value: _onsetLabel,
            onTap: onPickOnset,
          ),
        ),
      ],
    );
  }
}

class _OptionChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;

  const _OptionChip({
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppTheme.bgCard,
      borderRadius: BorderRadius.circular(AppTheme.radiusChip),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppTheme.radiusChip),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppTheme.radiusChip),
            border: Border.all(color: AppTheme.border),
          ),
          child: Row(
            children: [
              Icon(icon, size: 16, color: AppTheme.accent),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                        fontSize: 10, color: AppTheme.textMuted),
                  ),
                  Text(
                    value,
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

class _ActionButton extends StatefulWidget {
  final VoidCallback? onPressed;
  final IconData icon;
  final String label;
  final Color color;
  final bool loading;

  const _ActionButton({
    required this.onPressed,
    required this.icon,
    required this.label,
    required this.color,
    this.loading = false,
  });

  @override
  State<_ActionButton> createState() => _ActionButtonState();
}

class _ActionButtonState extends State<_ActionButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    return GestureDetector(
      onTapDown: enabled ? (_) => setState(() => _pressed = true) : null,
      onTapUp: enabled
          ? (_) {
              setState(() => _pressed = false);
              widget.onPressed!();
            }
          : null,
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1.0,
        duration: AppTheme.animFast,
        curve: AppTheme.easeOutCurve,
        child: Container(
          height: AppTheme.btnHeight,
          decoration: BoxDecoration(
            color: enabled ? widget.color : widget.color.withValues(alpha: 0.4),
            borderRadius: BorderRadius.circular(AppTheme.radiusBtn),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              widget.loading
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white),
                    )
                  : Icon(widget.icon, size: 18, color: Colors.white),
              const SizedBox(width: 7),
              Text(
                widget.label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
