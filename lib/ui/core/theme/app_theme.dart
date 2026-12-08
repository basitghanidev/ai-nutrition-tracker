import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Application theme using bundled local Signika & Nunito fonts (no network stall)
/// and crisp explicit button colors.
abstract final class AppTheme {
  static ThemeData light() {
    const colorScheme = ColorScheme.light(
      primary: AppColors.primaryGreenDark,
      onPrimary: Colors.white,
      secondary: AppColors.coral,
      onSecondary: Colors.white,
      surface: Colors.white,
      onSurface: AppColors.textDark,
      error: AppColors.coralText,
      onError: Colors.white,
    );

    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      fontFamily: 'Signika',
      scaffoldBackgroundColor: Colors.white,
      colorScheme: colorScheme,
    );

    return base.copyWith(
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontFamily: 'Signika',
          fontSize: 12,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.6,
          color: AppColors.headingDark,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primaryGreen,
          foregroundColor: Colors.white,
          textStyle: const TextStyle(
            fontFamily: 'Signika',
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primaryGreenDark,
          side: const BorderSide(color: AppColors.primaryGreenDark),
          textStyle: const TextStyle(
            fontFamily: 'Signika',
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.primaryGreenDark,
          textStyle: const TextStyle(
            fontFamily: 'Signika',
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        selectedColor: AppColors.mintSurface,
        backgroundColor: AppColors.creamSurface,
        labelStyle: const TextStyle(
          fontFamily: 'Signika',
          color: AppColors.textDark,
          fontWeight: FontWeight.w500,
        ),
        side: BorderSide.none,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.primaryGreenDark,
        contentTextStyle: const TextStyle(
          fontFamily: 'Signika',
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: Colors.white,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        elevation: 6,
      ),
    );
  }

  static const TextStyle splashBrand = TextStyle(
    fontFamily: 'Nunito',
    fontSize: 25,
    fontWeight: FontWeight.w800,
    color: AppColors.splashWordmark,
    letterSpacing: -0.24,
  );
}
