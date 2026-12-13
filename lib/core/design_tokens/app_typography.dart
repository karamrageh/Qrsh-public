import 'dart:ui' show FontFeature;

import 'package:material_ui/material_ui.dart';

/// Central typography tokens.
///
/// IBM Plex Sans Arabic is the UI family; Space Grotesk is reserved for
/// financial numbers and compatible Latin display text.
///
/// No style in this file carries a colour. Colour is supplied by the theme, per
/// brightness, through [TextTheme.apply]. A hardcoded colour here is what made
/// every text style dark-on-dark in the dark theme.
abstract final class AppTypography {
  static const String uiFamily = 'IBM Plex Sans Arabic';
  static const String numberFamily = 'Space Grotesk';

  static TextTheme get textTheme => const TextTheme(
    displayLarge: TextStyle(
      fontFamily: uiFamily,
      fontSize: 40,
      fontWeight: FontWeight.w600,
      height: 1.15,
    ),
    displayMedium: TextStyle(
      fontFamily: uiFamily,
      fontSize: 32,
      fontWeight: FontWeight.w600,
      height: 1.2,
    ),
    headlineMedium: TextStyle(
      fontFamily: uiFamily,
      fontSize: 24,
      fontWeight: FontWeight.w600,
      height: 1.25,
    ),
    titleLarge: TextStyle(
      fontFamily: uiFamily,
      fontSize: 20,
      fontWeight: FontWeight.w600,
    ),
    titleMedium: TextStyle(
      fontFamily: uiFamily,
      fontSize: 16,
      fontWeight: FontWeight.w600,
    ),
    bodyLarge: TextStyle(fontFamily: uiFamily, fontSize: 15, height: 1.5),
    bodyMedium: TextStyle(fontFamily: uiFamily, fontSize: 14, height: 1.45),
    labelLarge: TextStyle(
      fontFamily: uiFamily,
      fontSize: 14,
      fontWeight: FontWeight.w600,
    ),
    labelMedium: TextStyle(
      fontFamily: uiFamily,
      fontSize: 12,
      fontWeight: FontWeight.w500,
    ),
  );

  /// Monetary and numeric values use the dedicated Latin family, with tabular
  /// figures so digits hold their column when a value animates.
  ///
  /// [color] is optional. When it is null the style inherits the surrounding
  /// text colour, which is what makes this correct in both themes. Pass a colour
  /// only when the figure itself must be positive or negative.
  static TextStyle number({
    double size = 28,
    FontWeight weight = FontWeight.w600,
    Color? color,
  }) {
    return TextStyle(
      fontFamily: numberFamily,
      fontSize: size,
      fontWeight: weight,
      color: color,
      letterSpacing: -0.5,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }
}
