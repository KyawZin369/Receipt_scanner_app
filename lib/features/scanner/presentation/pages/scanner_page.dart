import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/extensions/context_extension.dart';
import '../../../../domain/entities/scan_image_input.dart';
import '../../../../shared/widgets/app_loading.dart';
import '../bloc/scanner_bloc.dart';
import '../widgets/scan_result_sheet.dart';
import '../widgets/scanner_overlay.dart';

class ScannerPage extends StatelessWidget {
  const ScannerPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ScannerBloc>(),
      child: const _ScannerView(),
    );
  }
}

class _ScannerView extends StatefulWidget {
  const _ScannerView();

  @override
  State<_ScannerView> createState() => _ScannerViewState();
}

class _ScannerViewState extends State<_ScannerView> {
  CameraController? _controller;
  late final TextRecognizer _textRecognizer;
  bool _torchOn = false;
  bool _initializingCamera = true;
  bool _capturing = false;

  @override
  void initState() {
    super.initState();
    _textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);
    _initCamera();
  }

  Future<void> _initCamera() async {
    final permission = await Permission.camera.request();
    if (!permission.isGranted || !mounted) {
      setState(() => _initializingCamera = false);
      return;
    }

    final cameras = await availableCameras();
    if (cameras.isEmpty || !mounted) {
      setState(() => _initializingCamera = false);
      return;
    }

    final selectedCamera = cameras.firstWhere(
      (camera) => camera.lensDirection == CameraLensDirection.back,
      orElse: () => cameras.first,
    );

    final controller = CameraController(
      selectedCamera,
      ResolutionPreset.high,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.jpeg,
    );
    await controller.initialize();
    if (!mounted) {
      await controller.dispose();
      return;
    }

    setState(() {
      _controller = controller;
      _initializingCamera = false;
    });
  }

  @override
  void dispose() {
    _controller?.dispose();
    _textRecognizer.close();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    final file = await ImagePicker().pickImage(
      source: source,
      imageQuality: 88,
    );
    if (file == null || !mounted) return;
    await _processImage(file);
  }

  Future<void> _takePhoto() async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized || _capturing) {
      return;
    }
    setState(() => _capturing = true);
    try {
      final file = await controller.takePicture();
      if (!mounted) return;
      await _processImage(file);
    } finally {
      if (mounted) {
        setState(() => _capturing = false);
      }
    }
  }

  Future<void> _processImage(XFile file) async {
    final bytes = await file.readAsBytes();
    final name = file.name.trim().isNotEmpty ? file.name : 'scan.jpg';
    final recognizedText = await _extractText(file.path);
    if (!mounted) return;
    final scannerBloc = context.read<ScannerBloc>();
    scannerBloc.add(
      ScannerImagePickedEvent(
        ScanImageInput(
          bytes: bytes,
          filename: name,
          recognizedText: recognizedText,
        ),
      ),
    );
  }

  Future<String> _extractText(String imagePath) async {
    try {
      final recognizedText = await _textRecognizer.processImage(
        InputImage.fromFilePath(imagePath),
      );
      return recognizedText.text.trim();
    } catch (_) {
      return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ScannerBloc, ScannerState>(
      listener: (context, state) {
        if (state is ScannerSuccess) {
          ScanResultSheet.show(context, state.receipt).whenComplete(() {
            if (!mounted || !context.mounted) return;
            final bloc = context.read<ScannerBloc>();
            if (bloc.state is ScannerSuccess) {
              bloc.add(const ScannerResetEvent());
            }
          });
        }
        if (state is ScannerSaved) {
          final name = state.receipt.displayTitle;
          context.showSnackBar('Expense saved: $name');
        }
        if (state is ScannerError) {
          context.showSnackBar(state.message, isError: true);
          context.read<ScannerBloc>().add(const ScannerResetEvent());
        }
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          children: [
            Positioned.fill(child: _buildCameraPreview()),
            const ScannerOverlay(),
            _TopBar(
              torchOn: _torchOn,
              onToggleTorch: () {
                setState(() => _torchOn = !_torchOn);
                final controller = _controller;
                if (controller != null && controller.value.isInitialized) {
                  controller.setFlashMode(
                    _torchOn ? FlashMode.torch : FlashMode.off,
                  );
                }
              },
              onClose: () => Navigator.of(context).pop(),
            ),
            Center(
              child: Transform.translate(
                offset: const Offset(0, 130),
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 32),
                  child: Text(
                    'Frame the receipt, then take a photo or import from gallery',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      height: 1.35,
                    ),
                  ),
                ),
              ),
            ),
            _BottomActions(
              onTakePhoto: _takePhoto,
              onPickGallery: () => _pickImage(ImageSource.gallery),
            ),
            BlocBuilder<ScannerBloc, ScannerState>(
              buildWhen: (p, c) => c is ScannerScanning || p is ScannerScanning,
              builder: (_, state) {
                if (state is! ScannerScanning) {
                  return const SizedBox.shrink();
                }
                return ColoredBox(
                  color: Colors.black54,
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const AppLoading(),
                        const Gap(16),
                        Text(
                          'Scan data is loading…',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.9),
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const Gap(6),
                        Text(
                          'Talking to your receipt API',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.65),
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCameraPreview() {
    if (_initializingCamera) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24),
          child: Text(
            'Camera permission is required for live scanning.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white70, fontSize: 14),
          ),
        ),
      );
    }
    return CameraPreview(controller);
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.torchOn,
    required this.onToggleTorch,
    required this.onClose,
  });
  final bool torchOn;
  final VoidCallback onToggleTorch;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _NavBtn(icon: Icons.close_rounded, onTap: onClose),
            const Text(
              'Scan receipt',
              style: TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
            _NavBtn(
              icon: torchOn ? Icons.flash_on_rounded : Icons.flash_off_rounded,
              onTap: onToggleTorch,
              active: torchOn,
            ),
          ],
        ),
      ),
    );
  }
}

class _NavBtn extends StatelessWidget {
  const _NavBtn({required this.icon, required this.onTap, this.active = false});
  final IconData icon;
  final VoidCallback onTap;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: active
              ? AppColors.primary.withValues(alpha: 0.85)
              : Colors.white.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: Colors.white, size: 20),
      ),
    );
  }
}

class _BottomActions extends StatelessWidget {
  const _BottomActions({
    required this.onTakePhoto,
    required this.onPickGallery,
  });
  final VoidCallback onTakePhoto;
  final VoidCallback onPickGallery;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.bottomCenter,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.only(bottom: 28, left: 20, right: 20),
          child: Row(
            children: [
              Expanded(
                child: _ActionChipBtn(
                  icon: Icons.photo_camera_rounded,
                  label: 'Take photo',
                  onTap: onTakePhoto,
                ),
              ),
              const Gap(12),
              Expanded(
                child: _ActionChipBtn(
                  icon: Icons.photo_library_outlined,
                  label: 'Gallery',
                  onTap: onPickGallery,
                  outlined: true,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionChipBtn extends StatelessWidget {
  const _ActionChipBtn({
    required this.icon,
    required this.label,
    required this.onTap,
    this.outlined = false,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(32),
        child: Ink(
          decoration: BoxDecoration(
            color: outlined
                ? Colors.transparent
                : AppColors.primary.withValues(alpha: 0.92),
            borderRadius: BorderRadius.circular(32),
            border: Border.all(
              color: outlined
                  ? Colors.white.withValues(alpha: 0.45)
                  : Colors.transparent,
              width: 1.5,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: Colors.white, size: 22),
                const Gap(8),
                Text(
                  label,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
