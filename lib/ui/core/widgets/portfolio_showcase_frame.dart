import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Renders the app natively full-screen on mobile phones/tablets and inside a
/// sleek interactive smartphone device mockup when opened on a wide Desktop/Portfolio browser.
class PortfolioShowcaseFrame extends StatelessWidget {
  const PortfolioShowcaseFrame({super.key, required this.child});

  final Widget child;

  static const Size _phoneViewport = Size(390, 844);

  @override
  Widget build(BuildContext context) {
    if (!kIsWeb) return child;

    final screenSize = MediaQuery.sizeOf(context);
    if (screenSize.width < 600) {
      return child;
    }

    final showSidePanel = screenSize.width >= 960;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0E2718), Color(0xFF153B24), Color(0xFF0A1D12)],
          ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 20),
        child: Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              if (showSidePanel) ...[
                Flexible(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.2),
                            ),
                          ),
                          child: const Text(
                            'INTERACTIVE PORTFOLIO DEMO',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.1,
                              color: AppColors.splashWordmark,
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        const Text(
                          'kcal — AI Nutrition &\nCalorie Tracker',
                          style: TextStyle(
                            fontSize: 36,
                            fontWeight: FontWeight.w700,
                            height: 1.15,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          'Full-stack Flutter app with on-device Food-101 ONNX vision recognition, Nutrition Facts Tables, 7-day calorie & hydration diary, and OpenFoodFacts search — 100% ready to explore with zero API keys required.',
                          style: TextStyle(
                            fontSize: 15,
                            height: 1.55,
                            color: Colors.white.withValues(alpha: 0.86),
                          ),
                        ),
                        const SizedBox(height: 18),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.16),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text(
                                'App Theme: ',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white70,
                                ),
                              ),
                              ...const [
                                Color(0xFF1F7A3E),
                                Color(0xFFE85A47),
                                Color(0xFF5D579E),
                                Color(0xFFFAF3E8),
                              ].map(
                                (c) => Container(
                                  width: 14,
                                  height: 14,
                                  margin: const EdgeInsets.only(right: 6),
                                  decoration: BoxDecoration(
                                    color: c,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Colors.white54,
                                      width: 1,
                                    ),
                                  ),
                                ),
                              ),
                              const Text(
                                'Signika • Zero-Key Mode',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.splashWordmark,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),
                        const Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            _ShowcaseBadge(
                              icon: Icons.memory_rounded,
                              label: 'On-Device ONNX AI',
                            ),
                            _ShowcaseBadge(
                              icon: Icons.table_chart_outlined,
                              label: 'Nutrition Facts Table',
                            ),
                            _ShowcaseBadge(
                              icon: Icons.history_rounded,
                              label: '7-Day Calorie & Water Log',
                            ),
                            _ShowcaseBadge(
                              icon: Icons.fastfood_outlined,
                              label: 'Try Scan → Hamburger Sample',
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 48),
              ],
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1B1F1D),
                      borderRadius: BorderRadius.circular(52),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.22),
                        width: 2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.55),
                          blurRadius: 48,
                          offset: const Offset(0, 24),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 96,
                          height: 20,
                          margin: const EdgeInsets.only(bottom: 10),
                          decoration: BoxDecoration(
                            color: Colors.black,
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(38),
                          child: SizedBox(
                            width: _phoneViewport.width,
                            height: _phoneViewport.height,
                            child: MediaQuery(
                              data: MediaQuery.of(context).copyWith(
                                size: _phoneViewport,
                                padding: const EdgeInsets.only(
                                  top: 12,
                                  bottom: 10,
                                ),
                              ),
                              child: child,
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
        ),
      ),
    );
  }
}

class _ShowcaseBadge extends StatelessWidget {
  const _ShowcaseBadge({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: AppColors.splashWordmark),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
