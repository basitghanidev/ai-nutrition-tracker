import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image_picker_android/image_picker_android.dart';
import 'package:image_picker_platform_interface/image_picker_platform_interface.dart';

import '../../../../data/repositories/nutrition_repository.dart';
import '../../../../data/services/huggingface_food_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_toast.dart';
import 'scan_results_screen.dart';

/// Live camera + gallery food scanner screen matching Figma `101:891`
/// powered by On-Device Hugging Face Food-101 (`mobilenet_v2_food101.onnx`)
/// and optional Cloud / Local server inference.
class ScanFoodScreen extends StatefulWidget {
  const ScanFoodScreen({
    super.key,
    required this.repository,
    required this.foodService,
    this.enableLiveCamera = true,
  });

  final NutritionRepository repository;
  final HuggingFaceFoodService foodService;
  final bool enableLiveCamera;

  @override
  State<ScanFoodScreen> createState() => _ScanFoodScreenState();
}

class _ScanFoodScreenState extends State<ScanFoodScreen>
    with WidgetsBindingObserver {
  final ImagePicker _picker = ImagePicker();

  List<CameraDescription> _cameras = const [];
  CameraController? _cameraController;
  int _cameraIndex = 0;
  bool _cameraInitializing = false;
  bool _cameraReady = false;
  String? _cameraError;
  bool _flashOn = false;
  bool _isAnalyzing = false;
  bool _showingResults = false;
  Uint8List? _selectedBytes;
  bool _useDemoSample = false;

  static const _samplePresets = [
    ('hamburger', 'assets/images/photos/scan_burger_photo.png', 'Hamburger'),
    ('caesar_salad', 'assets/images/photos/hot_greens.png', 'Salad Bowl'),
    ('apple_pie', 'assets/images/photos/cat_fresh_fruits.jpg', 'Fruits'),
    ('pizza', 'assets/images/photos/hot_pumpkins.png', 'Pumpkin'),
  ];
  int _presetIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (!kIsWeb) {
      final platform = ImagePickerPlatform.instance;
      if (platform is ImagePickerAndroid) {
        platform.useAndroidPhotoPicker = true;
      }
    }
    widget.foodService.warmUpOnDeviceModel();
    if (widget.enableLiveCamera && !kIsWeb) {
      _initCamera();
    } else {
      _useDemoSample = !widget.enableLiveCamera;
    }
  }

  Future<void> _initCamera() async {
    if (!mounted) return;
    setState(() {
      _cameraInitializing = true;
      _cameraError = null;
    });

    try {
      _cameras = await availableCameras();
      if (!mounted) return;
      if (_cameras.isEmpty) {
        setState(() {
          _cameraInitializing = false;
          _cameraError = 'No camera detected on this device.';
        });
        return;
      }
      await _startCameraController(_cameras[_cameraIndex]);
    } on CameraException catch (e) {
      if (!mounted) return;
      setState(() {
        _cameraInitializing = false;
        _cameraReady = false;
        _cameraError = e.description ?? 'Camera permission or hardware error.';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _cameraInitializing = false;
        _cameraReady = false;
        _cameraError = 'Camera unavailable ($e).';
      });
    }
  }

  Future<void> _startCameraController(CameraDescription camera) async {
    final previous = _cameraController;
    _cameraController = null;
    if (previous != null) {
      await previous.dispose();
    }

    final controller = CameraController(
      camera,
      ResolutionPreset.high,
      enableAudio: false,
    );

    try {
      await controller.initialize();
      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() {
        _cameraController = controller;
        _cameraReady = true;
        _cameraInitializing = false;
        _cameraError = null;
      });
    } on CameraException catch (e) {
      await controller.dispose();
      if (!mounted) return;
      setState(() {
        _cameraReady = false;
        _cameraInitializing = false;
        _cameraError = e.description ?? 'Could not open camera preview.';
      });
    } catch (e) {
      await controller.dispose();
      if (!mounted) return;
      setState(() {
        _cameraReady = false;
        _cameraInitializing = false;
        _cameraError = 'Camera preview error: $e';
      });
    }
  }

  Future<void> _stopCamera() async {
    final controller = _cameraController;
    _cameraController = null;
    if (mounted) {
      setState(() {
        _cameraReady = false;
        _cameraInitializing = false;
        _flashOn = false;
      });
    }
    if (controller != null) {
      try {
        if (controller.value.isInitialized) {
          await controller.setFlashMode(FlashMode.off);
        }
      } catch (_) {}
      await controller.dispose();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused) {
      _stopCamera();
    } else if (state == AppLifecycleState.resumed &&
        !_isAnalyzing &&
        !_showingResults &&
        _selectedBytes == null &&
        widget.enableLiveCamera &&
        !kIsWeb &&
        _cameras.isNotEmpty) {
      _startCameraController(_cameras[_cameraIndex]);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _cameraController?.dispose();
    _cameraController = null;
    super.dispose();
  }

  Future<void> _toggleFlash() async {
    final next = !_flashOn;
    setState(() => _flashOn = next);
    final controller = _cameraController;
    if (controller != null && controller.value.isInitialized) {
      try {
        await controller.setFlashMode(next ? FlashMode.torch : FlashMode.off);
      } catch (_) {}
    }
  }

  Future<void> _pickFromGallery() async {
    if (_isAnalyzing) return;
    try {
      final file = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        imageQuality: 85,
      );
      if (file == null) return;
      final lowerName = file.name.toLowerCase();
      final mime = (file.mimeType ?? '').toLowerCase();
      const videoExts = ['.mp4', '.mov', '.avi', '.mkv', '.webm', '.3gp'];
      if (mime.startsWith('video/') ||
          videoExts.any((ext) => lowerName.endsWith(ext))) {
        if (mounted) {
          showAppSuccessToast(
            context,
            'Please choose a food photo (JPG/PNG), not a video.',
          );
        }
        return;
      }
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      setState(() {
        _selectedBytes = bytes;
        _useDemoSample = false;
      });
      await _stopCamera();
      await _analyzeBytes(bytes, displayBytes: bytes);
    } on FormatException {
      if (mounted) {
        setState(() {
          _selectedBytes = null;
          _isAnalyzing = false;
        });
        showAppSuccessToast(
          context,
          'Could not read image. Please pick a JPG or PNG photo.',
        );
      }
    } catch (_) {}
  }

  Future<void> _openNativeCamera() async {
    if (_isAnalyzing) return;
    try {
      final file = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1024,
        imageQuality: 85,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      setState(() {
        _selectedBytes = bytes;
        _useDemoSample = false;
      });
      await _stopCamera();
      await _analyzeBytes(bytes, displayBytes: bytes);
    } catch (_) {}
  }

  Future<void> _flipCameraOrSwitch() async {
    if (_selectedBytes != null) {
      setState(() => _selectedBytes = null);
      return;
    }

    if (_cameras.length > 1) {
      _cameraIndex = (_cameraIndex + 1) % _cameras.length;
      setState(() => _cameraReady = false);
      await _startCameraController(_cameras[_cameraIndex]);
      return;
    }

    if (widget.enableLiveCamera && !kIsWeb && !_cameraReady) {
      await _openNativeCamera();
      return;
    }

    setState(() {
      _useDemoSample = true;
      _presetIndex = (_presetIndex + 1) % _samplePresets.length;
    });
  }

  Future<void> _captureAndAnalyze() async {
    if (_isAnalyzing) return;

    if (_selectedBytes != null) {
      await _stopCamera();
      await _analyzeBytes(_selectedBytes!, displayBytes: _selectedBytes);
      return;
    }

    if (_cameraReady && _cameraController != null) {
      setState(() => _isAnalyzing = true);
      try {
        final picture = await _cameraController!.takePicture();
        final bytes = await picture.readAsBytes();
        if (!mounted) return;
        setState(() {
          _selectedBytes = bytes;
        });
        await _stopCamera();
        await _analyzeBytes(bytes, displayBytes: bytes);
      } catch (_) {
        if (mounted) {
          setState(() => _isAnalyzing = false);
          await _openNativeCamera();
        }
      }
      return;
    }

    if (_useDemoSample || !widget.enableLiveCamera) {
      final preset = _samplePresets[_presetIndex];
      final bytes = (await rootBundle.load(preset.$2)).buffer.asUint8List();
      await _analyzeBytes(bytes, displayBytes: bytes, hintLabel: preset.$1);
      return;
    }

    // Web or camera unavailable: launch native camera/file picker instead of a fake placeholder!
    await _openNativeCamera();
  }

  Future<void> _analyzeReferencePreset((String, String, String) preset) async {
    if (_isAnalyzing) return;
    final bytes = (await rootBundle.load(preset.$2)).buffer.asUint8List();
    if (!mounted) return;
    setState(() {
      _selectedBytes = bytes;
      _useDemoSample = false;
    });
    await _stopCamera();
    await _analyzeBytes(
      bytes,
      displayBytes: bytes,
      hintLabel: preset.$1,
      isReferenceSample: true,
    );
  }

  Future<void> _analyzeBytes(
    Uint8List bytes, {
    Uint8List? displayBytes,
    String? hintLabel,
    bool isReferenceSample = false,
  }) async {
    if (!mounted) return;
    setState(() => _isAnalyzing = true);

    try {
      await _stopCamera();
      final scanResult = await widget.foodService.classifyFood(
        bytes,
        apiToken: widget.repository.hfToken,
        geminiApiKey: widget.repository.geminiApiKey,
        localEndpoint: widget.repository.hfLocalEndpoint,
        preferLocalServer: widget.repository.useLocalServer,
        hintLabel: hintLabel,
        isReferenceSample: isReferenceSample,
      );

      if (!mounted) return;
      _showingResults = true;
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => ScanResultsScreen(
            repository: widget.repository,
            foodService: widget.foodService,
            scanResult: scanResult,
            capturedImageBytes: displayBytes,
          ),
        ),
      );
      _showingResults = false;
      if (mounted) {
        setState(() {
          _selectedBytes = null;
          _isAnalyzing = false;
        });
        if (widget.enableLiveCamera && !kIsWeb) {
          await _initCamera();
        }
      }
    } finally {
      _showingResults = false;
      if (mounted) setState(() => _isAnalyzing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final activeAsset = _samplePresets[_presetIndex].$2;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Positioned.fill(
            bottom: 136,
            child: _buildPreviewSurface(activeAsset),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 96,
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xD6000000), Color(0x00333333)],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    tooltip: 'Close scanner',
                    onPressed: () => context.pop(),
                    icon: SvgPicture.asset(
                      'assets/icons/scan_close_white.svg',
                      width: 18,
                      height: 18,
                      excludeFromSemantics: true,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.56),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      _isAnalyzing
                          ? 'Analyzing Food-101...'
                          : _cameraReady
                          ? 'Live Camera • On-Device HF AI'
                          : 'AI Food Scanner • HF Food-101',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  Semantics(
                    toggled: _flashOn,
                    child: IconButton(
                      tooltip: _flashOn ? 'Turn flash off' : 'Turn flash on',
                      onPressed: _toggleFlash,
                      icon: Opacity(
                        opacity: _flashOn ? 1.0 : 0.75,
                        child: SvgPicture.asset(
                          'assets/icons/scan_flash.svg',
                          width: 16,
                          height: 24,
                          excludeFromSemantics: true,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_isAnalyzing)
            Center(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 110),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.72),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(width: 12),
                      Text(
                        'Identifying food & nutrition...',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            )
          else if (_selectedBytes != null || _cameraReady || _useDemoSample)
            Center(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 136),
                child: SvgPicture.asset(
                  'assets/icons/scan_viewfinder.svg',
                  width: 240,
                  height: 240,
                  excludeFromSemantics: true,
                ),
              ),
            ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 178,
            child: SizedBox(
              height: 52,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: _samplePresets.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final preset = _samplePresets[index];
                  return InkWell(
                    onTap: () => _analyzeReferencePreset(preset),
                    borderRadius: BorderRadius.circular(24),
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(6, 6, 12, 6),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.68),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.25),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(18),
                            child: Image.asset(
                              preset.$2,
                              width: 34,
                              height: 34,
                              fit: BoxFit.cover,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            preset.$3,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              height: 168,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: SafeArea(
                top: false,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Semantics(
                      button: true,
                      label: 'Pick food photo from gallery',
                      excludeSemantics: true,
                      child: InkWell(
                        onTap: _pickFromGallery,
                        borderRadius: BorderRadius.circular(12),
                        child: SizedBox(
                          width: 48,
                          height: 48,
                          child: Center(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.asset(
                                'assets/images/photos/scan_gallery_thumb.png',
                                width: 40,
                                height: 40,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Semantics(
                      button: true,
                      label: 'Scan and identify food',
                      excludeSemantics: true,
                      child: InkWell(
                        onTap: _captureAndAnalyze,
                        customBorder: const CircleBorder(),
                        child: Container(
                          width: 72,
                          height: 72,
                          decoration: const BoxDecoration(
                            color: AppColors.coralSoft,
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: _isAnalyzing
                              ? const SizedBox(
                                  width: 28,
                                  height: 28,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 3,
                                    color: Colors.white,
                                  ),
                                )
                              : Container(
                                  width: 40,
                                  height: 40,
                                  decoration: const BoxDecoration(
                                    color: AppColors.coral,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                        ),
                      ),
                    ),
                    Semantics(
                      button: true,
                      label: 'Flip camera or open camera',
                      excludeSemantics: true,
                      child: InkWell(
                        onTap: _flipCameraOrSwitch,
                        borderRadius: BorderRadius.circular(12),
                        child: SizedBox(
                          width: 48,
                          height: 48,
                          child: Center(
                            child: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: AppColors.creamSurface,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              alignment: Alignment.center,
                              child: SvgPicture.asset(
                                'assets/icons/scan_flip.svg',
                                width: 26,
                                height: 26,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPreviewSurface(String activeAsset) {
    if (_selectedBytes != null) {
      return Image.memory(_selectedBytes!, fit: BoxFit.cover);
    }

    if (_cameraReady && _cameraController != null) {
      final size = _cameraController!.value.previewSize;
      return ClipRect(
        child: FittedBox(
          fit: BoxFit.cover,
          child: SizedBox(
            width: size?.height ?? 375,
            height: size?.width ?? 660,
            child: CameraPreview(_cameraController!),
          ),
        ),
      );
    }

    if (_useDemoSample) {
      return Image.asset(activeAsset, fit: BoxFit.cover);
    }

    if (_cameraInitializing) {
      return const ColoredBox(
        color: Color(0xFF141414),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(color: AppColors.primaryGreen),
              SizedBox(height: 14),
              Text(
                'Starting camera...',
                style: TextStyle(color: Colors.white70, fontSize: 15),
              ),
            ],
          ),
        ),
      );
    }

    return ColoredBox(
      color: const Color(0xFF141414),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.camera_alt_rounded,
                size: 56,
                color: AppColors.primaryGreen,
              ),
              const SizedBox(height: 12),
              Text(
                _cameraError ??
                    'Point your camera or choose a food photo to analyze.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white70, fontSize: 14),
              ),
              const SizedBox(height: 18),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                alignment: WrapAlignment.center,
                children: [
                  FilledButton.icon(
                    onPressed: _openNativeCamera,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primaryGreen,
                      foregroundColor: Colors.white,
                    ),
                    icon: const Icon(Icons.camera_alt, size: 18),
                    label: const Text('Take Photo'),
                  ),
                  OutlinedButton.icon(
                    onPressed: _pickFromGallery,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white54),
                    ),
                    icon: const Icon(Icons.photo_library_outlined, size: 18),
                    label: const Text('Gallery'),
                  ),
                  if (widget.enableLiveCamera && !kIsWeb)
                    TextButton(
                      onPressed: _initCamera,
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.coralSoft,
                      ),
                      child: const Text('Retry Live Camera'),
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
