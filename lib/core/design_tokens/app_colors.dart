import 'package:material_ui/material_ui.dart';

/// QRSH colour palette.
///
/// Two layers. The brand primitives at the top are the raw values from the QRSH
/// brand system. The semantic tokens below them are what the theme consumes.
/// Widgets should read `Theme.of(context).colorScheme` or the theme extensions,
/// not these constants directly.
///
/// Every text token meets 4.5:1 against the surface it is used on. Every border
/// that defines a control edge meets 3:1. The measured ratios are in
/// QRSH_DESIGN_SYSTEM section 2 and were re-measured for these exact values.
abstract final class AppColors {
  // -- Brand primitives ------------------------------------------------------
  static const Color abyss = Color(0xFF04121F);
  static const Color deep = Color(0xFF0A1F44);
  static const Color trench = Color(0xFF0A2A4A);
  static const Color foam = Color(0xFFEAF6FF);
  static const Color paper = Color(0xFFF4F7FA);
  static const Color haze = Color(0xFFEDF2F7);
  static const Color electric = Color(0xFF1E6BFF);
  static const Color electricDeep = Color(0xFF1554D8);
  static const Color biolum = Color(0xFF22E0C8);
  static const Color sky = Color(0xFF5CC8FF);
  static const Color skyDeep = Color(0xFF0B63B8);
  static const Color coral = Color(0xFFFF6B5A);
  static const Color coralDeep = Color(0xFFC0392B);
  static const Color amber = Color(0xFFFFB020);
  static const Color amberDeep = Color(0xFF9A6200);
  static const Color green = Color(0xFF2ED47A);
  static const Color greenDeep = Color(0xFF157A44);
  static const Color tealDeep = Color(0xFF0B7C6C);
  static const Color slate = Color(0xFF738A9F);

  // -- Text ------------------------------------------------------------------
  // Light theme text is solid, never alpha, so two translucent layers can never
  // compound into an unreadable value.
  static const Color ink = Color(0xFF0A1F44); // 15.11 on paper
  static const Color inkMuted = Color(
    0xFF5E7386,
  ); // 4.92 on white, 4.57 on paper
  static const Color inkDisabled = Color(0xFF7E8E9C);

  static const Color foamText = Color(0xFFEAF6FF); // 17.21 on abyss
  static const Color foamMuted = Color(0xFF8996A1); // 5.37 on deep
  static const Color foamDisabled = Color(0xFF5B6974);

  // -- Borders ---------------------------------------------------------------
  /// Decorative separation only. Never a control edge.
  static const Color borderSubtleLight = Color(0x1A0A1F44); // ink at 10%
  static const Color borderSubtleDark = Color(0x13EAF6FF); // foam at 7.5%

  /// Every interactive boundary: field edges, card edges on press, tab frames.
  static const Color borderStrongLight = Color(
    0xFF738A9F,
  ); // 3.58 white / 3.33 paper
  static const Color borderStrongDark = Color(
    0x5CEAF6FF,
  ); // foam 36%: 3.11 abyss / 3.05 deep

  static const Color focusRingLight = Color(0xFF1554D8);
  static const Color focusRingDark = Color(0xFF5CC8FF);

  // -- Status ----------------------------------------------------------------
  static const Color successLight = Color(0xFF157A44); // 5.39 on white
  static const Color successDark = Color(0xFF2ED47A); // 9.73 on abyss
  static const Color warningLight = Color(0xFF9A6200); // 5.10 on white
  static const Color warningDark = Color(0xFFFFB020); // 10.33 on abyss
  static const Color errorLight = Color(0xFFC0392B); // 5.44 on white
  static const Color errorDark = Color(
    0xFFFF6B5A,
  ); // 6.75 on abyss, 5.81 on deep
  static const Color infoLight = Color(0xFF0B63B8);
  static const Color infoDark = Color(0xFF5CC8FF);

  // -- Money -----------------------------------------------------------------
  /// Growing: assets, savings, XP, progress that accumulates.
  static const Color positiveLight = Color(0xFF157A44);
  static const Color positiveDark = Color(0xFF2ED47A);

  /// Leaving: spending, liabilities.
  static const Color negativeLight = Color(0xFFC0392B);
  static const Color negativeDark = Color(0xFFFF6B5A);

  // ---------------------------------------------------------------------------
  // Legacy names, retained so existing call sites keep compiling.
  //
  // They now resolve to brand values. New code should use the semantic tokens
  // above or the theme. These will be removed once the screens have moved.
  // ---------------------------------------------------------------------------
  static const Color midnightNavy = abyss;
  static const Color deepOcean = deep;
  static const Color softWhite = foam;
  static const Color skyBlue = sky;
  static const Color lightBackground = paper;
  static const Color lightPrimary = electricDeep;
  static const Color digitalBlue = electric;

  /// Deprecated. This value measures 2.41:1 on [paper] and fails AA.
  ///
  /// It is deliberately left at its old value rather than repointed, because a
  /// single constant cannot be correct in both themes and a wrong repoint would
  /// make dark mode worse. The theme now supplies the muted colour per
  /// brightness through `colorScheme.onSurfaceVariant`, so anything that reads
  /// that is already fixed. The remaining direct uses are listed in
  /// docs/TOKEN_MIGRATION.md and are a screen-level fix.
  static const Color softSlate = Color(0xFF94A3B8);

  static const Color success = successLight;
  static const Color warning = warningLight;
  static const Color error = errorLight;

  static const Color primary = electricDeep;
  static const Color primaryDark = abyss;
  static const Color primaryLight = sky;
  static const Color accent = electric;
  static const Color background = paper;
  static const Color surface = Colors.white;
  static const Color onPrimary = Colors.white;
  static const Color onSurface = ink;
  static const Color onSurfaceMuted = inkMuted;
  static const Color outline = borderStrongLight;
}
