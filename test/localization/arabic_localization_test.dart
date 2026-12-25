import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qrsh/app/qrsh_app.dart';
import 'package:qrsh/core/localization/app_strings.dart';
import 'package:qrsh/core/settings/app_settings_controller.dart';
import 'package:qrsh/core/settings/settings_storage.dart';
import 'package:qrsh/core/persistence/app_database.dart';
import 'package:qrsh/features/finance/finance_service.dart';
import 'package:qrsh/features/shell/presentation/amount_keypad.dart';

import '../support/identity_fixtures.dart';

AppSettingsController _controller({
  required String locale,
  ThemeMode theme = ThemeMode.light,
  InMemorySettingsStorage? storage,
}) {
  return AppSettingsController(
    storage:
        storage ??
        InMemorySettingsStorage({
          AppSettingsController.localeKey: locale,
          AppSettingsController.onboardingKey: 'true',
          AppSettingsController.themeKey: theme.name,
        }),
  );
}

MaterialApp _app(WidgetTester tester) =>
    tester.widget<MaterialApp>(find.byType(MaterialApp));

/// The most recent service created for a pumped app. Each app uses its own
/// in-memory database so tests never open the real application database (and
/// never overlap two instances of the same database class).
FinanceService? _activeFinance;

Future<void> _pumpApp(
  WidgetTester tester,
  AppSettingsController controller,
) async {
  if (_activeFinance != null) {
    await tester.pumpWidget(const SizedBox.shrink());
    await _activeFinance?.close();
  }
  final database = AppDatabase(NativeDatabase.memory());
  final finance = FinanceService(database: database, settings: controller);
  _activeFinance = finance;
  await controller.load();
  await tester.pumpWidget(
    QrshApp(
      settingsController: controller,
      financeService: finance,
      identityService: testIdentity(),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  tearDown(() async {
    await _activeFinance?.close();
    _activeFinance = null;
  });

  testWidgets('cold start with Arabic selected renders without exceptions', (
    WidgetTester tester,
  ) async {
    await _pumpApp(tester, _controller(locale: 'ar'));

    expect(_app(tester).locale, const Locale('ar'));
    expect(find.text('صافي الثروة'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('cold start with English selected renders without exceptions', (
    WidgetTester tester,
  ) async {
    await _pumpApp(tester, _controller(locale: 'en'));

    expect(_app(tester).locale, const Locale('en'));
    expect(find.text('Net worth'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('switching English to Arabic updates locale and strings', (
    WidgetTester tester,
  ) async {
    final controller = _controller(locale: 'en');
    await _pumpApp(tester, controller);
    expect(_app(tester).locale, const Locale('en'));

    await controller.setLocale(const Locale('ar'));
    await tester.pumpAndSettle();

    expect(_app(tester).locale, const Locale('ar'));
    expect(find.text('صافي الثروة'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('switching Arabic to English updates locale and strings', (
    WidgetTester tester,
  ) async {
    final controller = _controller(locale: 'ar');
    await _pumpApp(tester, controller);
    expect(_app(tester).locale, const Locale('ar'));

    await controller.setLocale(const Locale('en'));
    await tester.pumpAndSettle();

    expect(_app(tester).locale, const Locale('en'));
    expect(find.text('Net worth'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Material widgets are localized in Arabic and English', (
    WidgetTester tester,
  ) async {
    for (final locale in [const Locale('en'), const Locale('ar')]) {
      await _pumpApp(tester, _controller(locale: locale.languageCode));

      final context = tester.element(find.byType(Navigator));
      final material = MaterialLocalizations.of(context);
      final expected = await GlobalMaterialLocalizations.delegate.load(locale);
      expect(Localizations.localeOf(context), locale);
      expect(material.backButtonTooltip, expected.backButtonTooltip);
      expect(material.cancelButtonLabel, expected.cancelButtonLabel);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    }
  });

  test('the Journey tab is labelled Journey in both languages', () {
    // The founder overruled the earlier "Learn" label: the destination is the
    // user's progress, and the tab says so in both languages.
    expect(const AppStrings(Locale('en')).journeyTab, 'Journey');
    expect(const AppStrings(Locale('ar')).journeyTab, 'رحلة');
  });

  testWidgets('all navigation destinations render in Arabic', (
    WidgetTester tester,
  ) async {
    await _pumpApp(tester, _controller(locale: 'ar'));

    final s = const AppStrings(Locale('ar'));
    for (final label in [s.money, s.wealth, s.journeyTab, s.home]) {
      await tester.tap(find.text(label).last);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('Quick Add renders and closes in Arabic', (
    WidgetTester tester,
  ) async {
    await _pumpApp(tester, _controller(locale: 'ar'));

    final s = const AppStrings(Locale('ar'));
    await tester.tap(find.text(s.addTab));
    await tester.pumpAndSettle();

    // The sheet opens on its own keypad in Arabic too, with the types and the
    // amount in Arabic numerals.
    expect(find.byType(AmountKeypad), findsOneWidget);
    expect(find.text(s.addExpense), findsOneWidget);
    expect(find.text('٥'), findsOneWidget);
    expect(find.text(s.close), findsOneWidget);

    await tester.tap(find.text(s.close));
    await tester.pumpAndSettle();
    expect(find.byType(AmountKeypad), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('light and dark themes render in both languages', (
    WidgetTester tester,
  ) async {
    for (final locale in ['en', 'ar']) {
      for (final theme in ThemeMode.values) {
        await _pumpApp(tester, _controller(locale: locale, theme: theme));

        expect(_app(tester).themeMode, theme);
        expect(_app(tester).darkTheme, isNotNull);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
      }
    }
  });

  test('locale preference persists across an application restart', () async {
    final storage = InMemorySettingsStorage({
      AppSettingsController.onboardingKey: 'true',
    });
    final first = AppSettingsController(storage: storage);
    await first.load();
    await first.setLocale(const Locale('ar'));

    final second = AppSettingsController(storage: storage);
    await second.load();

    expect(second.locale, const Locale('ar'));
  });
}
