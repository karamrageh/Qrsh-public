import 'package:material_ui/material_ui.dart';

/// Approved QRSH colour palette.
///
/// Hex values come from the Sprint 1 brief and must not be changed ad hoc.
/// Semantic aliases keep older code compiling while new code should use the
/// named palette tokens or the [ColorScheme] from `AppTheme`.
abstract final class AppColors {
  static const Color midnightNavy = Color(0xFF0B1220);
  static const Color digitalBlue = Color(0xFF579CFF);
  static const Color deepOcean = Color(0xFF142238);
  static const Color skyBlue = Color(0xFF93C5FD);
  static const Color softSlate = Color(0xFF94A3B8);
  static const Color softWhite = Color(0xFFF1F5F9);
  static const Color lightBackground = Color(0xFFF5F8FC);
  static const Color lightPrimary = Color(0xFF2563EB);

  static const Color success = Color(0xFF2F855A);
  static const Color warning = Color(0xFFB45309);
  static const Color error = Color(0xFFB91C1C);

  // Legacy semantic aliases retained for Sprint 0 code/tests.
  static const Color primary = lightPrimary;
  static const Color primaryDark = midnightNavy;
  static const Color primaryLight = skyBlue;
  static const Color accent = digitalBlue;
  static const Color background = lightBackground;
  static const Color surface = Colors.white;
  static const Color onPrimary = Colors.white;
  static const Color onSurface = midnightNavy;
  static const Color onSurfaceMuted = softSlate;
  static const Color outline = Color(0xFFD8E2F0);
}
