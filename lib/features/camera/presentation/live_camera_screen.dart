import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../core/theme/app_theme.dart';
import '../domain/visibility_filter.dart';

class LiveCameraScreen extends StatefulWidget {
  const LiveCameraScreen({super.key});

  @override
  State<LiveCameraScreen> createState() => _LiveCameraScreenState();
}

class _LiveCameraScreenState extends State<LiveCameraScreen>
    with WidgetsBindingObserver {
  CameraController? _controller;
  List<CameraDescription> _cameras = const [];
  int _cameraIndex = 0;
  bool _loading = true;
  bool _enhanced = true;
  bool _nightMode = false;
  double _intensity = 0.45;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initializeCamera();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive || state == AppLifecycleState.paused) {
      final controller = _controller;
      _controller = null;
      if (controller != null) controller.dispose();
    } else if (state == AppLifecycleState.resumed) {
      _initializeCamera();
    }
  }

  Future<void> _initializeCamera({int? cameraIndex}) async {
    if (mounted) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }

    try {
      final cameras = _cameras.isEmpty ? await availableCameras() : _cameras;
      if (cameras.isEmpty) throw CameraException('NoCamera', 'No camera was found.');
      final selectedIndex = cameraIndex ?? _cameraIndex;
      final safeIndex = selectedIndex.clamp(0, cameras.length - 1).toInt();
      final previous = _controller;
      _controller = null;
      await previous?.dispose();

      final next = CameraController(
        cameras[safeIndex],
        ResolutionPreset.high,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.yuv420,
      );
      await next.initialize();
      if (!mounted) {
        await next.dispose();
        return;
      }
      setState(() {
        _cameras = cameras;
        _cameraIndex = safeIndex;
        _controller = next;
        _loading = false;
      });
    } on CameraException catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = _cameraMessage(error);
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Camera could not start: $error';
      });
    }
  }

  String _cameraMessage(CameraException error) {
    if (error.code.toLowerCase().contains('accessdenied')) {
      return 'Camera permission was denied. Allow camera access in Android settings.';
    }
    if (error.code == 'NoCamera') return 'No camera is available on this device.';
    return 'Camera error: ${error.description ?? error.code}';
  }

  Future<void> _changeCamera() async {
    if (_cameras.length < 2) return;
    final nextIndex = (_cameraIndex + 1) % _cameras.length;
    await _initializeCamera(cameraIndex: nextIndex);
  }

  Future<void> _openPermissionSettings() async {
    await openAppSettings();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        titleSpacing: 0,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Live vision', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
            Text('Camera processing stays on this device',
                style: TextStyle(color: AppColors.muted, fontSize: 10)),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Switch camera',
            onPressed: _cameras.length > 1 && !_loading ? _changeCamera : null,
            icon: const Icon(Icons.cameraswitch_outlined),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 4, 14, 0),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(22),
                child: Container(
                  color: const Color(0xFF0B1117),
                  width: double.infinity,
                  child: _cameraContent(controller),
                ),
              ),
            ),
          ),
          _controls(),
        ],
      ),
    );
  }

  Widget _cameraContent(CameraController? controller) {
    if (_loading) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: AppColors.cyan),
            SizedBox(height: 14),
            Text('Starting device camera…', style: TextStyle(color: AppColors.muted)),
          ],
        ),
      );
    }
    if (_error != null || controller == null || !controller.value.isInitialized) {
      return _cameraError();
    }

    Widget preview = CameraPreview(controller);
    if (_enhanced) {
      preview = ColorFiltered(
        colorFilter: VisibilityFilter.contrast(_intensity, nightMode: _nightMode),
        child: preview,
      );
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        Center(child: AspectRatio(aspectRatio: controller.value.aspectRatio, child: preview)),
        Positioned(
          top: 14,
          left: 14,
          child: _Pill(
            icon: _enhanced ? Icons.tune_rounded : Icons.remove_red_eye_outlined,
            label: _enhanced ? 'CONTRAST ASSIST' : 'ORIGINAL',
            color: _enhanced ? AppColors.cyan : Colors.white,
          ),
        ),
        const Positioned(
          top: 14,
          right: 14,
          child: _Pill(icon: Icons.circle, label: 'LIVE', color: AppColors.danger),
        ),
        const Positioned(
          left: 14,
          right: 14,
          bottom: 14,
          child: _SafetyChip(),
        ),
      ],
    );
  }

  Widget _cameraError() => Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.videocam_off_outlined, color: AppColors.warning, size: 42),
              const SizedBox(height: 14),
              Text(_error ?? 'Camera unavailable',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
              const SizedBox(height: 18),
              OutlinedButton.icon(
                onPressed: _openPermissionSettings,
                icon: const Icon(Icons.settings_outlined, size: 17),
                label: const Text('Open app settings'),
              ),
              TextButton(onPressed: _initializeCamera, child: const Text('Try again')),
            ],
          ),
        ),
      );

  Widget _controls() => SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 15, 20, 16),
          decoration: const BoxDecoration(
            color: AppColors.surface,
            border: Border(top: BorderSide(color: AppColors.line)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Display assist',
                            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                        SizedBox(height: 3),
                        Text('Contrast only · no fog removal',
                            style: TextStyle(color: AppColors.muted, fontSize: 10)),
                      ],
                    ),
                  ),
                  SegmentedButton<bool>(
                    showSelectedIcon: false,
                    segments: const [
                      ButtonSegment(value: false, label: Text('Original')),
                      ButtonSegment(value: true, label: Text('Assist')),
                    ],
                    selected: {_enhanced},
                    onSelectionChanged: (selection) =>
                        setState(() => _enhanced = selection.first),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  const Text('Intensity',
                      style: TextStyle(color: AppColors.muted, fontSize: 11)),
                  Expanded(
                    child: Slider(
                      value: _intensity,
                      onChanged: _enhanced ? (value) => setState(() => _intensity = value) : null,
                    ),
                  ),
                  Text('${(_intensity * 100).round()}%',
                      style: const TextStyle(color: Colors.white, fontSize: 11)),
                ],
              ),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                dense: true,
                title: const Text('Night display assist', style: TextStyle(fontSize: 13)),
                subtitle: const Text('Adjusts brightness and contrast only',
                    style: TextStyle(color: AppColors.muted, fontSize: 10)),
                value: _nightMode,
                activeTrackColor: AppColors.cyan,
                onChanged: (value) => setState(() => _nightMode = value),
              ),
              const SizedBox(height: 3),
              const Text(
                'This view may reduce image fidelity. It does not detect hazards or reveal obscured objects.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.muted, fontSize: 10, height: 1.35),
              ),
            ],
          ),
        ),
      );
}

class _Pill extends StatelessWidget {
  const _Pill({required this.icon, required this.label, required this.color});

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: const Color(0xD90B1117),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: color.withValues(alpha: 0.4)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 11),
            const SizedBox(width: 6),
            Text(label,
                style: TextStyle(
                  color: color,
                  fontSize: 9,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.8,
                )),
          ],
        ),
      );
}

class _SafetyChip extends StatelessWidget {
  const _SafetyChip();

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0xE610171F),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFF5C4827)),
        ),
        child: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: AppColors.warning, size: 16),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Contrast assist can change appearance. Do not use it to judge road safety.',
                style: TextStyle(color: Color(0xFFE6D1A7), fontSize: 10, height: 1.3),
              ),
            ),
          ],
        ),
      );
}
