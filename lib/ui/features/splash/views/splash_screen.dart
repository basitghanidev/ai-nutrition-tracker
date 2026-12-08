import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../../../data/repositories/nutrition_repository.dart';
import '../../../../data/services/huggingface_food_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';

/// Splash screen matching Figma `101:1893`. Pre-warms storage, SVGs, and ONNX session.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, required this.repository, this.foodService});

  final NutritionRepository repository;
  final HuggingFaceFoodService? foodService;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    unawaited(widget.foodService?.warmUpOnDeviceModel());
    await Future.wait([widget.repository.init(), _precacheSvgs()]);
    if (!mounted) return;
    _timer = Timer(const Duration(milliseconds: 900), _navigateNext);
  }

  Future<void> _precacheSvgs() async {
    const assets = [
      'assets/icons/icon_home_bold.svg',
      'assets/icons/icon_home_light.svg',
      'assets/icons/icon_search_bold.svg',
      'assets/icons/icon_search_light.svg',
      'assets/icons/icon_scan_bold.svg',
      'assets/icons/icon_camera_bold.svg',
      'assets/icons/icon_heart_bold.svg',
      'assets/icons/icon_heart_light.svg',
      'assets/icons/icon_profile_bold.svg',
      'assets/icons/icon_profile_light.svg',
      'assets/images/illustrations/cat_fruits.svg',
      'assets/images/illustrations/cat_vegetables.svg',
      'assets/images/illustrations/cat_snacks.svg',
    ];
    await Future.wait(
      assets.map((path) async {
        try {
          final loader = SvgAssetLoader(path);
          await svg.cache.putIfAbsent(
            loader.cacheKey(null),
            () => loader.loadBytes(null),
          );
        } catch (_) {}
      }),
    );
  }

  void _navigateNext() {
    if (!mounted) return;
    if (widget.repository.onboardingSeen) {
      context.go('/home');
    } else {
      context.go('/onboarding');
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _navigateNext,
      child: Scaffold(
        backgroundColor: AppColors.primaryGreenSurface,
        body: SafeArea(
          child: Center(
            child: Column(
              children: [
                const Spacer(flex: 5),
                SvgPicture.asset(
                  'assets/images/logo/kcal_white.svg',
                  width: 117,
                  height: 48,
                  semanticsLabel: 'kcal logo',
                ),
                const Spacer(flex: 4),
                const Text('ZUAMICA', style: AppTheme.splashBrand),
                const SizedBox(height: 56),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
