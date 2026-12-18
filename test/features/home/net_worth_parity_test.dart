import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    as flutter_localizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qrsh/core/localization/app_localizations.dart';
import 'package:qrsh/core/motion/animated_figure.dart';
import 'package:qrsh/core/settings/app_settings_controller.dart';
import 'package:qrsh/core/settings/settings_storage.dart';
import 'package:qrsh/features/finance/finance_service.dart';
import 'package:qrsh/features/finance/presentation/finance_figures.dart';
import 'package:qrsh/features/home/presentation/home_page.dart';
import 'package:qrsh/features/money/presentation/money_page.dart';
import 'package:qrsh/features/wealth/presentation/wealth_page.dart';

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

/// Reads the net worth the screen actually rendered, not the model behind it.
Future<String> _renderedNetWorth(WidgetTester tester, Widget page) async {
  await tester.pumpWidget(_wrap(page));
  await tester.pumpAndSettle();
  // The figure is an AnimatedFigure now: the value it was given is the value
  // the screen is showing (the transition only animates it in).
  final figure = tester.widget<AnimatedFigure>(find.byKey(netWorthValueKey));
  return figure.text;
}

Widget _home(AppSettingsController settings, FinanceService finance) {
  return withProviders(
    HomePage(onOpenProfile: () {}, onOpenSettings: () {}),
    settings: settings,
    finance: finance,
  );
}

Widget _money(AppSettingsController settings, FinanceService finance) {
  return withProviders(const MoneyPage(), settings: settings, finance: finance);
}

Widget _wealth(AppSettingsController settings, FinanceService finance) {
  return withProviders(
    const WealthPage(),
    settings: settings,
    finance: finance,
  );
}

void main() {
  group('Net worth is one number on every screen', () {
    testWidgets('Home and Wealth agree with live data', (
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
      addTearDown(() async {
        await fixture.dispose();
        settings.dispose();
      });
      await fixture.seedAccount(
        id: 'acc-cash',
        name: 'Cash',
        openingMinorUnits: 123456,
      );
      await fixture.service.initialize();

      final onHome = await _renderedNetWorth(
        tester,
        _home(settings, fixture.service),
      );
      final onWealth = await _renderedNetWorth(
        tester,
        _wealth(settings, fixture.service),
      );

      expect(onHome, onWealth);
      expect(onHome, contains('1,234'));
    });

    testWidgets('Home, Money and Wealth agree on the same figure', (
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
      addTearDown(() async {
        await fixture.dispose();
        settings.dispose();
      });
      await fixture.seedAccount(
        id: 'acc-cash',
        name: 'Cash',
        openingMinorUnits: 765432,
      );
      await fixture.service.initialize();

      final onHome = await _renderedNetWorth(
        tester,
        _home(settings, fixture.service),
      );
      final onMoney = await _renderedNetWorth(
        tester,
        _money(settings, fixture.service),
      );
      final onWealth = await _renderedNetWorth(
        tester,
        _wealth(settings, fixture.service),
      );

      expect(onMoney, onHome);
      expect(onWealth, onHome);
      expect(onHome, contains('7,654'));
    });

    testWidgets('Home and Wealth agree with demonstration data on', (
      WidgetTester tester,
    ) async {
      final fixture = FinanceTestFixture.create();
      final settings = AppSettingsController(
        storage: InMemorySettingsStorage({
          AppSettingsController.demoKey: 'true',
          AppSettingsController.localeKey: 'en',
        }),
      );
      await settings.load();
      addTearDown(() async {
        await fixture.dispose();
        settings.dispose();
      });
      await fixture.seedAccount(
        id: 'acc-cash',
        name: 'Cash',
        openingMinorUnits: 123456,
      );
      await fixture.service.initialize();

      final onHome = await _renderedNetWorth(
        tester,
        _home(settings, fixture.service),
      );
      final onWealth = await _renderedNetWorth(
        tester,
        _wealth(settings, fixture.service),
      );

      // The screens disagreed here before: Home showed the demonstration
      // figure and Wealth showed the live one.
      expect(onHome, onWealth);
      expect(onHome, isNot(contains('1,234')));
    });

    testWidgets('with nothing recorded no screen invents a zero', (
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

      final onHome = await _renderedNetWorth(
        tester,
        _home(settings, fixture.service),
      );
      final onWealth = await _renderedNetWorth(
        tester,
        _wealth(settings, fixture.service),
      );
      final onMoney = await _renderedNetWorth(
        tester,
        _money(settings, fixture.service),
      );

      // Home and Wealth say so in words; Money's strip shows a dash. None of
      // them prints a zero the user never entered.
      expect(onHome, 'Nothing recorded yet');
      expect(onWealth, 'Nothing recorded yet');
      expect(onMoney, '—');
      expect(onHome, isNot(contains('0.00')));
    });

    testWidgets('demonstration data is never the same as the live figure', (
      WidgetTester tester,
    ) async {
      final fixture = FinanceTestFixture.create();
      final settings = AppSettingsController(
        storage: InMemorySettingsStorage({
          AppSettingsController.demoKey: 'true',
          AppSettingsController.localeKey: 'en',
        }),
      );
      await settings.load();
      addTearDown(() async {
        await fixture.dispose();
        settings.dispose();
      });
      await fixture.seedAccount(
        id: 'acc-cash',
        name: 'Cash',
        openingMinorUnits: 123456,
      );
      await fixture.service.initialize();

      final demo = await _renderedNetWorth(
        tester,
        _home(settings, fixture.service),
      );

      await settings.setDemoData(false);
      final live = await _renderedNetWorth(
        tester,
        _home(settings, fixture.service),
      );

      expect(demo, isNot(live));
      expect(live, contains('1,234'));
    });
  });
}
