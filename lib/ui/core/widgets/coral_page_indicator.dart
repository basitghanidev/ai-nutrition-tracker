import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Animated coral pill indicator used on Onboarding and Home Article Carousel.
class CoralPageIndicator extends StatelessWidget {
  const CoralPageIndicator({
    super.key,
    required this.count,
    required this.currentIndex,
  });

  final int count;
  final int currentIndex;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Page ${currentIndex + 1} of $count',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(count, (index) {
          final isActive = index == currentIndex;
          return AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOut,
            margin: const EdgeInsets.symmetric(horizontal: 2),
            width: isActive ? 20 : 12,
            height: isActive ? 10 : 8,
            decoration: BoxDecoration(
              color: isActive ? AppColors.coral : AppColors.coralSoft,
              borderRadius: BorderRadius.circular(16),
            ),
          );
        }),
      ),
    );
  }
}
