import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qrsh/core/settings/app_settings_controller.dart';
import 'package:qrsh/core/settings/settings_storage.dart';

void main() {
  test('theme mode strings map to ThemeMode values', () {
    expect(AppSettingsController.themeModeFromString('dark'), ThemeMode.dark);
    expect(AppSettingsController.themeModeFromString('light'), ThemeMode.light);
    expect(
      AppSettingsController.themeModeFromString('system'),
      ThemeMode.system,
    );
    expect(AppSettingsController.themeModeFromString(null), isNull);
  });

  test('settings persist theme, locale, demo data and onboarding', () async {
    final storage = InMemorySettingsStorage();
    final controller = AppSettingsController(storage: storage);

    await controller.setThemeMode(ThemeMode.dark);
    await controller.setLocale(const Locale('ar'));
    await controller.setDemoData(false);
    await controller.completeOnboarding();

    expect(storage.values[AppSettingsController.themeKey], 'dark');
    expect(storage.values[AppSettingsController.localeKey], 'ar');
    expect(storage.values[AppSettingsController.demoKey], 'false');
    expect(storage.values[AppSettingsController.onboardingKey], 'true');

    final restored = AppSettingsController(storage: storage);
    await restored.load();

    expect(restored.themeMode, ThemeMode.dark);
    expect(restored.locale.languageCode, 'ar');
    expect(restored.demoData, isFalse);
    expect(restored.onboardingComplete, isTrue);
  });
}
