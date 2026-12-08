import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../../../data/repositories/nutrition_repository.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/coral_page_indicator.dart';
import '../../../core/widgets/figma_illustrations.dart';
import '../../../core/widgets/primary_green_button.dart';

class _OnboardingPageData {
  final String title;
  final String subtitle;
  final Widget illustration;

  const _OnboardingPageData({
    required this.title,
    required this.subtitle,
    required this.illustration,
  });
}

/// 3-page Onboarding flow matching Figma `101:1660`, `101:1513`, `101:1293`.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, required this.repository});

  final NutritionRepository repository;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _currentPage = 0;

  static final List<_OnboardingPageData> _pages = [
    const _OnboardingPageData(
      title: 'Eat Healthy',
      subtitle:
          'Maintaining good health should be the primary focus of everyone.',
      illustration: OnboardingEatHealthyIllustration(),
    ),
    const _OnboardingPageData(
      title: 'Healthy Recipes',
      subtitle: 'Browse thousands of healthy recipes from all over the world.',
      illustration: OnboardingCookingIllustration(),
    ),
    const _OnboardingPageData(
      title: 'Track Your Health',
      subtitle: 'With amazing inbuilt tools you can track your progress.',
      illustration: OnboardingTrackIllustration(),
    ),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _finishOnboarding() async {
    await widget.repository.completeOnboarding();
    if (!mounted) return;
    context.go('/home');
  }

  void _onGetStarted() {
    if (_currentPage < _pages.length - 1) {
      _controller.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      );
    } else {
      _finishOnboarding();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: IntrinsicHeight(
                      child: Column(
                        children: [
                          const SizedBox(height: 36),
                          SvgPicture.asset(
                            'assets/images/logo/kcal_green.svg',
                            width: 58.29,
                            height: 24,
                            semanticsLabel: 'kcal logo',
                            colorFilter: const ColorFilter.mode(
                              AppColors.primaryGreen,
                              BlendMode.srcIn,
                            ),
                          ),
                          const SizedBox(height: 28),
                          SizedBox(
                            height: 410,
                            child: PageView.builder(
                              controller: _controller,
                              itemCount: _pages.length,
                              onPageChanged: (i) =>
                                  setState(() => _currentPage = i),
                              itemBuilder: (context, index) {
                                final page = _pages[index];
                                return Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Flexible(
                                      child: FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: page.illustration,
                                      ),
                                    ),
                                    const SizedBox(height: 24),
                                    Text(
                                      page.title,
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 25,
                                        fontWeight: FontWeight.w600,
                                        letterSpacing: -0.24,
                                        height: 1.4,
                                        color: Colors.black.withValues(
                                          alpha: 0.85,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    SizedBox(
                                      width: 272,
                                      child: Text(
                                        page.subtitle,
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontSize: 17,
                                          fontWeight: FontWeight.w400,
                                          letterSpacing: -0.24,
                                          height: 1.4,
                                          color: Colors.black.withValues(
                                            alpha: 0.45,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 12),
                          CoralPageIndicator(
                            count: _pages.length,
                            currentIndex: _currentPage,
                          ),
                          const Spacer(),
                          const SizedBox(height: 28),
                          PrimaryGreenButton(
                            label: 'Get Started',
                            onPressed: _onGetStarted,
                          ),
                          const SizedBox(height: 16),
                          Wrap(
                            alignment: WrapAlignment.center,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              const Text(
                                'Already Have An Account? ',
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w400,
                                  color: Color(0xFF7C7C7C),
                                ),
                              ),
                              TextButton(
                                onPressed: _finishOnboarding,
                                style: TextButton.styleFrom(
                                  minimumSize: const Size(48, 48),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                  ),
                                  foregroundColor: AppColors.primaryGreenDark,
                                ),
                                child: const Text(
                                  'Log In',
                                  style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.primaryGreenDark,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 28),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
