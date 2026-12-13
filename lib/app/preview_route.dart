import 'package:material_ui/material_ui.dart';

import '../core/settings/app_settings_controller.dart';
import '../features/onboarding/presentation/onboarding_page.dart';
import '../features/profile/presentation/profile_page.dart';
import '../features/settings/presentation/settings_page.dart';
import '../features/shell/presentation/app_shell.dart';

/// Screenshot and manual-preview entry points, kept out of the root widget.
///
/// A web build can be opened at a named screen with query parameters. That is
/// a tool for producing screenshots and for looking at one screen without
/// tapping through the app; it is not part of how the app boots, and the root
/// widget should not have to know about it.
const bool isWebBuild = bool.fromEnvironment('dart.library.js_interop');

/// Applies the query parameters that only exist for previews.
void applyPreviewOverrides(AppSettingsController settings) {
  if (!isWebBuild) return;
  final params = Uri.base.queryParameters;
  switch (params['theme']) {
    case 'dark':
      settings.setThemeMode(ThemeMode.dark);
    case 'light':
      settings.setThemeMode(ThemeMode.light);
  }
  switch (params['lang']) {
    case 'ar':
      settings.setLocale(const Locale('ar'));
    case 'en':
      settings.setLocale(const Locale('en'));
  }
  if (params['demo'] == 'false') {
    settings.setDemoData(false);
  }
  if (params['screen'] != 'onboarding') {
    settings.completeOnboarding();
  }
}

/// The screen a preview asked for, or null when the app should boot normally.
Widget? previewScreen(AppSettingsController settings) {
  if (!isWebBuild) return null;
  return switch (Uri.base.queryParameters['screen']) {
    'onboarding' => OnboardingPage(settings: settings),
    'profile' => const ProfilePage(),
    'settings' => const SettingsPage(),
    'money' => const AppShell(initialIndex: 1),
    'wealth' => const AppShell(initialIndex: 2),
    'journey' => const AppShell(initialIndex: 3),
    'quick-add' => const AppShell(autoOpenQuickAdd: true),
    _ => null,
  };
}
