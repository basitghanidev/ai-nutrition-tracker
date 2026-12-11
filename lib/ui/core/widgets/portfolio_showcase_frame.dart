import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Renders the app natively full-screen on mobile phones/tablets and inside a
/// sleek interactive smartphone device mockup when opened on a wide Desktop/Portfolio browser.
class PortfolioShowcaseFrame extends StatelessWidget {
  const PortfolioShowcaseFrame({super.key, required this.child});

  final Widget child;

  static const Size _phoneViewport = Size(390, 844);
  static const Color _inkDark = Color(0xFF161B2E);
  static const Color _inkMuted = Color(0xFF545D78);
  static const Color _glassBorder = Color(0x14161B2E);

  @override
  Widget build(BuildContext context) {
    if (!kIsWeb) return child;

    final screenSize = MediaQuery.sizeOf(context);
    if (screenSize.width < 600) {
      return child;
    }

    final showSidePanel = screenSize.width >= 960;

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                stops: [0.0, 0.55, 1.0],
                colors: [
                  Color(0xFFFBF6F3),
                  Color(0xFFEEF1FA),
                  Color(0xFFE7ECFC),
                ],
              ),
            ),
          ),
          const Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment(-0.78, -0.78),
                    colors: [Color(0xBFFCCEB2), Color(0x00FCCEB2)],
                    radius: 0.95,
                  ),
                ),
              ),
            ),
          ),
          const Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment(0.78, 0.72),
                    colors: [Color(0xC9C6D3FC), Color(0x00C6D3FC)],
                    radius: 1.0,
                  ),
                ),
              ),
            ),
          ),
          const Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment(0.08, 0.0),
                    colors: [Color(0x6BD6F2E0), Color(0x00D6F2E0)],
                    radius: 0.8,
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 20),
            child: Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  if (showSidePanel) ...[
                    Flexible(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 430),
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
                                color: Colors.white.withValues(alpha: 0.85),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: _glassBorder),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Color(0x10141A30),
                                    blurRadius: 16,
                                    offset: Offset(0, 6),
                                  ),
                                ],
                              ),
                              child: const Text(
                                'INTERACTIVE PORTFOLIO DEMO',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.1,
                                  color: AppColors.primaryGreen,
                                ),
                              ),
                            ),
                            const SizedBox(height: 18),
                            const Text.rich(
                              TextSpan(
                                style: TextStyle(
                                  fontSize: 38,
                                  fontWeight: FontWeight.w700,
                                  height: 1.12,
                                  letterSpacing: -0.5,
                                  color: _inkDark,
                                ),
                                children: [
                                  TextSpan(text: 'kcal'),
                                  TextSpan(
                                    text: '.',
                                    style: TextStyle(color: AppColors.coral),
                                  ),
                                  TextSpan(
                                    text: ' AI Nutrition &\nCalorie Tracker',
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 14),
                            const Text(
                              'Full-stack Flutter app with on-device Food-101 ONNX vision recognition, Nutrition Facts Tables, 7-day calorie & hydration diary, OpenFoodFacts search, and optional Supabase cloud sync — 100% ready with zero API keys.',
                              style: TextStyle(
                                fontSize: 15,
                                height: 1.55,
                                color: _inkMuted,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 18),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.84),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: _glassBorder),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Color(0x0E141A30),
                                    blurRadius: 14,
                                    offset: Offset(0, 5),
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Text(
                                    'Palette: ',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: _inkMuted,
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
                                          color: const Color(0x28161B2E),
                                          width: 1,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const Text(
                                    'Signika • Zero-Key Mode',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.primaryGreen,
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
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Color(0xFF252938),
                              Color(0xFF11141E),
                              Color(0xFF1D2130),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(50),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.72),
                            width: 1.5,
                          ),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x3D141A30),
                              blurRadius: 56,
                              spreadRadius: -8,
                              offset: Offset(0, 28),
                            ),
                            BoxShadow(
                              color: Color(0x22141A30),
                              blurRadius: 22,
                              spreadRadius: -4,
                              offset: Offset(0, 12),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 92,
                              height: 18,
                              margin: const EdgeInsets.only(bottom: 10),
                              decoration: BoxDecoration(
                                color: const Color(0xFF0A0C12),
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
        ],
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
        color: Colors.white.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: PortfolioShowcaseFrame._glassBorder),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F141A30),
            blurRadius: 14,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: AppColors.primaryGreen),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: PortfolioShowcaseFrame._inkDark,
            ),
          ),
        ],
      ),
    );
  }
}
