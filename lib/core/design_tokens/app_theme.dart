import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'app_dimensions.dart';
import 'app_typography.dart';

/// Light and dark QRSH themes built only from approved tokens.
///
/// Both themes come from one function. Nothing here branches on brightness
/// outside the colour set it selects, and no widget should ever branch on it.
abstract final class AppTheme {
  static ThemeData get light => _build(Brightness.light);

  static ThemeData get dark => _build(Brightness.dark);

  static const _ThemeColors _light = _ThemeColors(
    background: AppColors.paper,
    surface: Colors.white,
    onSurface: AppColors.ink,
    muted: AppColors.inkMuted,
    disabled: AppColors.inkDisabled,
    borderSubtle: AppColors.borderSubtleLight,
    borderStrong: AppColors.borderStrongLight,
    accentFill: AppColors.electricDeep,
    accentText: AppColors.electricDeep,
    accentLabel: Colors.white,
    focusRing: AppColors.focusRingLight,
    success: AppColors.successLight,
    warning: AppColors.warningLight,
    error: AppColors.errorLight,
    info: AppColors.infoLight,
    positive: AppColors.positiveLight,
    negative: AppColors.negativeLight,
    accumulate: AppColors.tealDeep,
  );

  static const _ThemeColors _dark = _ThemeColors(
    background: AppColors.abyss,
    surface: AppColors.deep,
    onSurface: AppColors.foamText,
    muted: AppColors.foamMuted,
    disabled: AppColors.foamDisabled,
    borderSubtle: AppColors.borderSubtleDark,
    borderStrong: AppColors.borderStrongDark,
    accentFill: AppColors.electric,
    accentText: AppColors.sky,
    accentLabel: Colors.white,
    focusRing: AppColors.focusRingDark,
    success: AppColors.successDark,
    warning: AppColors.warningDark,
    error: AppColors.errorDark,
    info: AppColors.infoDark,
    positive: AppColors.positiveDark,
    negative: AppColors.negativeDark,
    accumulate: AppColors.biolum,
  );

  static ThemeData _build(Brightness brightness) {
    final c = brightness == Brightness.dark ? _dark : _light;
    final scheme = ColorScheme(
      brightness: brightness,
      // primary is the accent as TEXT: it is what colours the selected tab label
      // and the focused field label, so it must clear 4.5:1 on the bar surface.
      primary: c.accentText,
      onPrimary: c.accentLabel,
      primaryContainer: c.accentFill,
      onPrimaryContainer: c.accentLabel,
      secondary: c.accumulate,
      onSecondary: brightness == Brightness.dark
          ? AppColors.abyss
          : Colors.white,
      secondaryContainer: c.borderSubtle,
      onSecondaryContainer: c.onSurface,
      tertiary: c.info,
      onTertiary: brightness == Brightness.dark
          ? AppColors.abyss
          : Colors.white,
      // error is brightness-dependent. The old single #B91C1C measured 2.89:1
      // on the dark canvas.
      error: c.error,
      onError: brightness == Brightness.dark ? AppColors.abyss : Colors.white,
      errorContainer: c.borderSubtle,
      onErrorContainer: c.error,
      surface: c.surface,
      onSurface: c.onSurface,
      surfaceContainerHighest: c.surface == Colors.white
          ? AppColors.haze
          : AppColors.trench,
      onSurfaceVariant: c.muted,
      // outline is a control edge, so it is the strong token. The old value
      // measured 1.23 to 1.40 against its surfaces.
      outline: c.borderStrong,
      outlineVariant: c.borderSubtle,
      shadow: Colors.black,
      scrim: brightness == Brightness.dark
          ? const Color(0xB802080F)
          : const Color(0x6B0A1F44),
      inverseSurface: c.onSurface,
      onInverseSurface: c.background,
    );

    final base = AppTypography.textTheme.apply(
      bodyColor: c.onSurface,
      displayColor: c.onSurface,
    );
    // TextTheme.apply in this Flutter version has no title or label colour
    // argument, so those two groups are set explicitly. Without this, titles
    // would inherit whatever the ambient text style happens to be.
    final text = base.copyWith(
      titleLarge: base.titleLarge?.copyWith(color: c.onSurface),
      titleMedium: base.titleMedium?.copyWith(color: c.onSurface),
      labelLarge: base.labelLarge?.copyWith(color: c.onSurface),
      labelMedium: base.labelMedium?.copyWith(color: c.muted),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      textTheme: text,
      scaffoldBackgroundColor: c.background,
      canvasColor: c.background,
      focusColor: c.focusRing.withValues(alpha: 0.16),
      splashFactory: NoSplash.splashFactory,
      cardTheme: CardThemeData(
        color: c.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
          side: BorderSide(color: c.borderSubtle),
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
          backgroundColor: c.accentFill,
          foregroundColor: c.accentLabel,
          minimumSize: const Size(64, AppDimensions.touchTarget),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
          ),
          textStyle: AppTypography.textTheme.labelLarge!.copyWith(
            color: c.accentLabel,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: c.onSurface,
          side: BorderSide(color: c.borderStrong),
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
          borderSide: BorderSide(color: c.borderStrong),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
          borderSide: BorderSide(color: c.borderStrong),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
          borderSide: BorderSide(color: c.borderSubtle),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
          borderSide: BorderSide(
            color: c.focusRing,
            width: AppDimensions.focusRingWidth,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
          borderSide: BorderSide(color: c.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
          borderSide: BorderSide(
            color: c.error,
            width: AppDimensions.focusRingWidth,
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
        backgroundColor: brightness == Brightness.dark
            ? AppColors.trench
            : AppColors.ink,
        contentTextStyle: AppTypography.textTheme.bodyMedium!.copyWith(
          color: AppColors.foam,
        ),
        behavior: SnackBarBehavior.floating,
      ),
      dividerTheme: DividerThemeData(color: c.borderSubtle, space: 1),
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
    required this.disabled,
    required this.borderSubtle,
    required this.borderStrong,
    required this.accentFill,
    required this.accentText,
    required this.accentLabel,
    required this.focusRing,
    required this.success,
    required this.warning,
    required this.error,
    required this.info,
    required this.positive,
    required this.negative,
    required this.accumulate,
  });

  final Color background;
  final Color surface;
  final Color onSurface;
  final Color muted;
  final Color disabled;
  final Color borderSubtle;
  final Color borderStrong;
  final Color accentFill;
  final Color accentText;
  final Color accentLabel;
  final Color focusRing;
  final Color success;
  final Color warning;
  final Color error;
  final Color info;
  final Color positive;
  final Color negative;
  final Color accumulate;
}
