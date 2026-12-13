import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'app_dimensions.dart';
import 'app_typography.dart';

/// Light and dark QRSH themes built only from approved tokens.
abstract final class AppTheme {
  static ThemeData get light => _build(Brightness.light);

  static ThemeData get dark => _build(Brightness.dark);

  static _ThemeColors get _lightColors => const _ThemeColors(
    background: AppColors.lightBackground,
    surface: Colors.white,
    onSurface: AppColors.midnightNavy,
    muted: AppColors.softSlate,
    outline: Color(0xFFD8E2F0),
  );

  static _ThemeColors get _darkColors => const _ThemeColors(
    background: AppColors.midnightNavy,
    surface: AppColors.deepOcean,
    onSurface: AppColors.softWhite,
    muted: AppColors.softSlate,
    outline: Color(0xFF2B3A54),
  );

  static ThemeData _build(Brightness brightness) {
    final c = brightness == Brightness.dark ? _darkColors : _lightColors;
    final scheme = ColorScheme(
      brightness: brightness,
      primary: AppColors.lightPrimary,
      onPrimary: Colors.white,
      primaryContainer: brightness == Brightness.dark
          ? AppColors.deepOcean
          : AppColors.skyBlue.withValues(alpha: 0.35),
      onPrimaryContainer: brightness == Brightness.dark
          ? AppColors.softWhite
          : AppColors.midnightNavy,
      secondary: AppColors.digitalBlue,
      onSecondary: AppColors.midnightNavy,
      secondaryContainer: brightness == Brightness.dark
          ? const Color(0xFF1C3355)
          : AppColors.skyBlue.withValues(alpha: 0.25),
      onSecondaryContainer: c.onSurface,
      tertiary: AppColors.skyBlue,
      onTertiary: AppColors.midnightNavy,
      error: AppColors.error,
      onError: Colors.white,
      errorContainer: brightness == Brightness.dark
          ? const Color(0xFF44201F)
          : const Color(0xFFFEE2E2),
      onErrorContainer: brightness == Brightness.dark
          ? AppColors.softWhite
          : AppColors.midnightNavy,
      surface: c.surface,
      onSurface: c.onSurface,
      surfaceContainerHighest: brightness == Brightness.dark
          ? const Color(0xFF1A2A42)
          : AppColors.softWhite,
      onSurfaceVariant: c.muted,
      outline: c.outline,
      outlineVariant: c.outline.withValues(alpha: 0.6),
      shadow: Colors.black26,
      scrim: Colors.black54,
      inverseSurface: brightness == Brightness.dark
          ? AppColors.softWhite
          : AppColors.midnightNavy,
      onInverseSurface: brightness == Brightness.dark
          ? AppColors.midnightNavy
          : AppColors.softWhite,
    );

    final text = AppTypography.textTheme.apply(
      bodyColor: c.onSurface,
      displayColor: c.onSurface,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      textTheme: text,
      scaffoldBackgroundColor: c.background,
      canvasColor: c.background,
      cardTheme: CardThemeData(
        color: c.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
          side: BorderSide(color: c.outline.withValues(alpha: 0.7)),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: c.background,
        foregroundColor: c.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: AppTypography.textTheme.titleLarge!.copyWith(
          color: c.onSurface,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.lightPrimary,
          foregroundColor: Colors.white,
          minimumSize: const Size(64, AppDimensions.touchTarget),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
          ),
          textStyle: AppTypography.textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: c.onSurface,
          side: BorderSide(color: c.outline),
          minimumSize: const Size(64, AppDimensions.touchTarget),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.spaceMd,
          vertical: AppDimensions.spaceMd,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
          borderSide: BorderSide(color: c.outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
          borderSide: BorderSide(color: c.outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
          borderSide: const BorderSide(
            color: AppColors.lightPrimary,
            width: 1.5,
          ),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: c.surface,
        modalBackgroundColor: c.surface,
        showDragHandle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppDimensions.sheetRadius),
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.midnightNavy,
        contentTextStyle: AppTypography.textTheme.bodyMedium!.copyWith(
          color: AppColors.softWhite,
        ),
        behavior: SnackBarBehavior.floating,
      ),
      dividerTheme: DividerThemeData(color: c.outline, space: 1),
      visualDensity: VisualDensity.adaptivePlatformDensity,
    );
  }
}

class _ThemeColors {
  const _ThemeColors({
    required this.background,
    required this.surface,
    required this.onSurface,
    required this.muted,
    required this.outline,
  });

  final Color background;
  final Color surface;
  final Color onSurface;
  final Color muted;
  final Color outline;
}
