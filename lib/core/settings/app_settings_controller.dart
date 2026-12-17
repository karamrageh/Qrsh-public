import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../localization/app_strings.dart';
import 'settings_storage.dart';

/// Persisted user preferences for theme, language, onboarding and preview data.
///
/// Demo (preview) data is presentational only and never written to the
/// financial database. In **production** builds demo data is disabled by
/// default so a fresh install shows the user's real (empty) records rather
/// than demonstration figures. Demo mode remains enabled by default in
/// **debug/test** builds and can always be toggled explicitly with
/// [setDemoData]. The default can also be forced at build time via the
/// `QRSH_DEMO_DATA` dart-define flag.
class AppSettingsController extends ChangeNotifier {
  /// Whether demo data should be enabled by default for the current build.
  ///
  /// True in debug/test builds (so the UI is previewable out of the box),
  /// false in release builds. Overridable with `--dart-define=QRSH_DEMO_DATA=true`.
  static bool get defaultDemoData =>
      bool.fromEnvironment('QRSH_DEMO_DATA', defaultValue: kDebugMode);
  AppSettingsController({SettingsStorage? storage, this.bootstrap = false})
    : _storage = storage ?? SharedPreferencesStorage();

  static const String themeKey = 'qrsh.theme_mode';
  static const String localeKey = 'qrsh.locale';
  static const String demoKey = 'qrsh.demo_data';
  static const String onboardingKey = 'qrsh.onboarding_complete';
  static const String soundKey = 'qrsh.sound_enabled';

  final SettingsStorage _storage;

  /// When true, persisted values load immediately for tests/previews.
  final bool bootstrap;

  ThemeMode _themeMode = ThemeMode.system;
  Locale _locale = const Locale('en');
  bool _demoData = defaultDemoData;
  bool _onboardingComplete = false;

  /// On by default: the sounds are quiet, one family, and only for things that
  /// happened. Anyone who does not want them turns them off here, and the
  /// device's silent mode silences them regardless.
  bool _soundEnabled = true;

  ThemeMode get themeMode => _themeMode;
  Locale get locale => _locale;
  bool get demoData => _demoData;
  bool get onboardingComplete => _onboardingComplete;
  bool get soundEnabled => _soundEnabled;
  AppStrings get strings => AppStrings(_locale);

  /// The same key/value store the settings use. Exposed so a service that
  /// records one fact - when the last backup was written - does not need a
  /// second storage of its own.
  SettingsStorage get storage => _storage;

  Future<void> load() async {
    final theme = await _storage.read(themeKey);
    final language = await _storage.read(localeKey);
    final demo = await _storage.read(demoKey);
    final onboarding = await _storage.read(onboardingKey);
    final sound = await _storage.read(soundKey);

    _themeMode = themeModeFromString(theme) ?? ThemeMode.system;
    _locale = language == 'ar' ? const Locale('ar') : const Locale('en');
    _demoData = demo == null ? defaultDemoData : demo != 'false';
    _onboardingComplete = onboarding == 'true';
    _soundEnabled = sound == null ? true : sound == 'true';
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();
    await _storage.write(themeKey, mode.name);
  }

  Future<void> setLocale(Locale value) async {
    _locale = value.languageCode == 'ar'
        ? const Locale('ar')
        : const Locale('en');
    notifyListeners();
    await _storage.write(localeKey, _locale.languageCode);
  }

  Future<void> setDemoData(bool value) async {
    _demoData = value;
    notifyListeners();
    await _storage.write(demoKey, value.toString());
  }

  Future<void> setSoundEnabled(bool value) async {
    _soundEnabled = value;
    notifyListeners();
    await _storage.write(soundKey, value.toString());
  }

  Future<void> completeOnboarding() async {
    _onboardingComplete = true;
    notifyListeners();
    await _storage.write(onboardingKey, 'true');
  }

  static ThemeMode? themeModeFromString(String? value) {
    return switch (value) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      'system' => ThemeMode.system,
      _ => null,
    };
  }
}
