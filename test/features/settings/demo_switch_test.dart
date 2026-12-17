import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    as flutter_localizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qrsh/core/localization/app_localizations.dart';
import 'package:qrsh/core/localization/app_strings.dart';
import 'package:qrsh/core/settings/app_settings_controller.dart';
import 'package:qrsh/core/settings/settings_storage.dart';
import 'package:qrsh/features/home/presentation/home_page.dart';
import 'package:qrsh/features/settings/presentation/settings_page.dart';

import '../finance/support/finance_test_fixture.dart';
import '../../support/providers.dart';

Widget _wrap(Widget page) {
  return MaterialApp(
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: const [
      GlobalMaterialLocalizations.delegate,
      flutter_localizations.GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
      AppLocalizations(),
    ],
    home: page,
  );
}

Widget _home(AppSettingsController settings, FinanceTestFixture fixture) {
  return withProviders(
    HomePage(onOpenProfile: () {}, onOpenSettings: () {}),
    settings: settings,
    finance: fixture.service,
  );
}

Widget _settingsPage(
  AppSettingsController settings,
  FinanceTestFixture fixture,
) {
  return withProviders(
    const SettingsPage(),
    settings: settings,
    finance: fixture.service,
  );
}

Future<({AppSettingsController settings, FinanceTestFixture fixture})>
_setup() async {
  final fixture = FinanceTestFixture.create();
  final settings = AppSettingsController(
    storage: InMemorySettingsStorage({
      AppSettingsController.demoKey: 'true',
      AppSettingsController.localeKey: 'en',
    }),
  );
  await settings.load();
  await fixture.service.initialize();
  return (settings: settings, fixture: fixture);
}

void main() {
  group('Demonstration data can be switched off', () {
    testWidgets('the switch turns demonstration figures off everywhere', (
      WidgetTester tester,
    ) async {
      final ctx = await _setup();
      addTearDown(() async {
        await ctx.fixture.dispose();
        ctx.settings.dispose();
      });
      final demoFigure = ctx.fixture.service.demoValues(
        const Locale('en'),
        const AppStrings(Locale('en')).currency,
      )['netWorth']!;

      await tester.pumpWidget(_wrap(_home(ctx.settings, ctx.fixture)));
      await tester.pumpAndSettle();
      expect(find.text(demoFigure), findsWidgets);

      await tester.pumpWidget(_wrap(_settingsPage(ctx.settings, ctx.fixture)));
      await tester.pumpAndSettle();
      // By key: the settings screen has more than one switch now, and a test
      // that taps "the switch" would tap whichever came first. Scrolled into
      // view first, because the screen grew a section above this one.
      final demoSwitch = find.descendant(
        of: find.byKey(demoDataSwitchKey),
        matching: find.byType(Switch),
      );
      await tester.ensureVisible(demoSwitch);
      await tester.pumpAndSettle();
      await tester.tap(demoSwitch);
      await tester.pumpAndSettle();
      expect(ctx.settings.demoData, isFalse);

      await tester.pumpWidget(_wrap(_home(ctx.settings, ctx.fixture)));
      await tester.pumpAndSettle();
      expect(find.text(demoFigure), findsNothing);
    });

    testWidgets('the Home banner opens the switch', (
      WidgetTester tester,
    ) async {
      final ctx = await _setup();
      addTearDown(() async {
        await ctx.fixture.dispose();
        ctx.settings.dispose();
      });

      var openedSettings = 0;
      await tester.pumpWidget(
        _wrap(
          withProviders(
            HomePage(
              onOpenProfile: () {},
              onOpenSettings: () => openedSettings++,
            ),
            settings: ctx.settings,
            finance: ctx.fixture.service,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('demo-banner-link')));
      await tester.pumpAndSettle();
      expect(openedSettings, 1);
    });

    testWidgets('with demonstration data off an empty app shows no figure', (
      WidgetTester tester,
    ) async {
      final fixture = FinanceTestFixture.create();
      final settings = AppSettingsController(
        storage: InMemorySettingsStorage({
          AppSettingsController.demoKey: 'false',
          AppSettingsController.localeKey: 'en',
        }),
      );
      await settings.load();
      await fixture.service.initialize();
      addTearDown(() async {
        await fixture.dispose();
        settings.dispose();
      });

      await tester.pumpWidget(_wrap(_home(settings, fixture)));
      await tester.pumpAndSettle();

      // No accounts, no transactions: an empty state, not a zero that looks
      // like a balance and not a demonstration figure.
      final s = const AppStrings(Locale('en'));
      expect(find.text(s.emptyBody), findsWidgets);
      expect(find.textContaining('EGP0.00'), findsNothing);
      expect(find.text('EGP128,430.00'), findsNothing);
    });

    testWidgets('the switch is in a Data section and says what it does', (
      WidgetTester tester,
    ) async {
      final ctx = await _setup();
      addTearDown(() async {
        await ctx.fixture.dispose();
        ctx.settings.dispose();
      });

      await tester.pumpWidget(_wrap(_settingsPage(ctx.settings, ctx.fixture)));
      await tester.pumpAndSettle();

      final s = const AppStrings(Locale('en'));
      expect(find.text(s.data), findsOneWidget);
      expect(find.byKey(demoDataSwitchKey), findsOneWidget);
    });
  });
}
