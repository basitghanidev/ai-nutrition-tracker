import 'package:flutter/material.dart';

/// Rich, high-contrast color tokens & elevation shadows for a polished
/// production nutrition app.
abstract final class AppColors {
  static const Color primaryGreen = Color(0xFF1F7A3E);
  static const Color primaryGreenSurface = Color(0xFF1F7A3E);
  static const Color primaryGreenDark = Color(0xFF145229);
  static const Color kcalBadgeGreen = Color(0xFF1F7A3E);
  static const Color splashWordmark = Color(0xFFD9F2DF);

  static const Color coral = Color(0xFFE85A47);
  static const Color coralText = Color(0xFFC43E2C);
  static const Color coralLight = Color(0xFFE85A47);
  static const Color coralArticle = Color(0xFFD94A38);
  static const Color coralSoft = Color(0xFFF6C2BA);

  static const Color creamSurface = Color(0xFFFAF3E8);
  static const Color creamBorder = Color(0xFFEDE0CC);
  static const Color amberSurface = Color(0xFFFDF2DF);
  static const Color amberBorder = Color(0xFFF3DDB4);
  static const Color roseSurface = Color(0xFFFCECE9);
  static const Color roseBorder = Color(0xFFF4CEC7);
  static const Color mintSurface = Color(0xFFE7F3E9);
  static const Color mintBorder = Color(0xFFC7E2CC);

  static const Color lavender = Color(0xFF5D579E);
  static const Color lavenderLight = Color(0xFF726CB5);
  static const Color lavenderText = Color(0xFF453F82);

  static const Color searchFill = Color(0xFFF2F3F2);
  static const Color hotCardBottom = Color(0xFFFFFFFF);

  static const Color headingDark = Color(0xFF111813);
  static const Color textDark = Color(0xFF1A221C);
  static const Color textBody = Color(0xFF263029);
  static const Color textMuted = Color(0xFF555E57);
  static const Color textSecondary = Color(0xFF5D665F);
  static const Color textSubtle = Color(0xFF5A635C);
  static const Color textPlaceholder = Color(0xFF7A827C);
  static const Color textGrey = Color(0xFF6B726D);
  static const Color textInput = Color(0xFF2B332D);
  static const Color emptyTitle = Color(0xFF424A44);

  static const Color fruitText = Color(0xFF5C150C);
  static const Color vegetableText = Color(0xFF163D22);
  static const Color snackText = Color(0xFF593800);
  static const Color articleDark = Color(0xFF2B120C);
  static const Color divider = Color(0xFFECEEEB);
}

abstract final class AppShadows {
  static List<BoxShadow> get card => [
    BoxShadow(
      color: const Color(0xFF142419).withValues(alpha: 0.08),
      blurRadius: 18,
      spreadRadius: 0,
      offset: const Offset(0, 8),
    ),
    BoxShadow(
      color: const Color(0xFF142419).withValues(alpha: 0.04),
      blurRadius: 4,
      spreadRadius: 0,
      offset: const Offset(0, 2),
    ),
  ];

  static List<BoxShadow> get subtle => [
    BoxShadow(
      color: const Color(0xFF142419).withValues(alpha: 0.06),
      blurRadius: 12,
      offset: const Offset(0, 4),
    ),
  ];

  static List<BoxShadow> get greenGlow => [
    BoxShadow(
      color: AppColors.primaryGreen.withValues(alpha: 0.28),
      blurRadius: 16,
      offset: const Offset(0, 6),
    ),
  ];
}
