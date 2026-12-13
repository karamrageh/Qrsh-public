import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Central typography tokens.
///
/// IBM Plex Sans Arabic is the UI family; Space Grotesk is reserved for
/// financial numbers and compatible Latin display text.
abstract final class AppTypography {
  static const String uiFamily = 'IBM Plex Sans Arabic';
  static const String numberFamily = 'Space Grotesk';

  static TextTheme get textTheme => const TextTheme(
    displayLarge: TextStyle(
      fontFamily: uiFamily,
      fontSize: 40,
      fontWeight: FontWeight.w600,
      height: 1.15,
      color: AppColors.midnightNavy,
    ),
    displayMedium: TextStyle(
      fontFamily: uiFamily,
      fontSize: 32,
      fontWeight: FontWeight.w600,
      height: 1.2,
      color: AppColors.midnightNavy,
    ),
    headlineMedium: TextStyle(
      fontFamily: uiFamily,
      fontSize: 24,
      fontWeight: FontWeight.w600,
      height: 1.25,
      color: AppColors.midnightNavy,
    ),
    titleLarge: TextStyle(
      fontFamily: uiFamily,
      fontSize: 20,
      fontWeight: FontWeight.w600,
      color: AppColors.midnightNavy,
    ),
    titleMedium: TextStyle(
      fontFamily: uiFamily,
      fontSize: 16,
      fontWeight: FontWeight.w600,
      color: AppColors.midnightNavy,
    ),
    bodyLarge: TextStyle(
      fontFamily: uiFamily,
      fontSize: 15,
      height: 1.5,
      color: AppColors.midnightNavy,
    ),
    bodyMedium: TextStyle(
      fontFamily: uiFamily,
      fontSize: 14,
      height: 1.45,
      color: AppColors.midnightNavy,
    ),
    labelLarge: TextStyle(
      fontFamily: uiFamily,
      fontSize: 14,
      fontWeight: FontWeight.w600,
      color: AppColors.midnightNavy,
    ),
    labelMedium: TextStyle(
      fontFamily: uiFamily,
      fontSize: 12,
      fontWeight: FontWeight.w500,
      color: AppColors.softSlate,
    ),
  );

  /// Monetary and numeric values use the dedicated Latin family.
  static TextStyle number({
    double size = 28,
    FontWeight weight = FontWeight.w600,
    Color color = AppColors.midnightNavy,
  }) {
    return TextStyle(
      fontFamily: numberFamily,
      fontSize: size,
      fontWeight: weight,
      color: color,
      letterSpacing: -0.5,
    );
  }
}
