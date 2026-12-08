import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Signature rounded sage-green CTA button matching Figma (`290x72`, radius `24`)
/// with crisp white label contrast and subtle elevation shadow.
class PrimaryGreenButton extends StatelessWidget {
  const PrimaryGreenButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.width = 290,
    this.height = 72,
  });

  final String label;
  final VoidCallback? onPressed;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(minWidth: width, minHeight: height),
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primaryGreen,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          elevation: 2,
          shadowColor: AppColors.primaryGreen.withValues(alpha: 0.35),
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.0,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}
