import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qrsh/core/config/app_build_info.dart';
import 'package:qrsh/core/localization/app_finance_format.dart';
import 'package:qrsh/core/localization/app_localizations.dart';
import 'package:qrsh/core/localization/app_strings.dart';
import 'package:qrsh/core/settings/app_settings_controller.dart';
import 'package:qrsh/core/settings/settings_storage.dart';
import 'package:qrsh/core/persistence/app_database.dart';
import 'package:qrsh/features/finance/domain/entities/account.dart';
import 'package:qrsh/features/finance/domain/entities/money.dart';
import 'package:qrsh/features/finance/finance_service.dart';
import 'package:qrsh/features/home/presentation/home_page.dart';
import 'package:qrsh/features/money/presentation/money_page.dart';
import 'package:qrsh/features/settings/presentation/settings_page.dart';
import 'package:qrsh/features/shell/presentation/quick_add_sheet.dart';

import '../../support/providers.dart';

class _HotfixFixture {
  _HotfixFixture({bool demo = false, String locale = 'en'})
    : _db = AppDatabase(NativeDatabase.memory()),
      settings = AppSettingsController(
        storage: InMemorySettingsStorage({
          AppSettingsController.demoKey: demo ? 'true' : 'false',
          AppSettingsController.localeKey: locale,
          AppSettingsController.onboardingKey: 'true',
        }),
      ) {
    service = FinanceService(database: _db, settings: settings);
  }

  final AppDatabase _db;
  final AppSettingsController settings;
  late final FinanceService service;
  bool _disposed = false;

  Future<void> init() async {
    await settings.load();
    await service.initialize();
  }

  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    await service.close();
    settings.dispose();
  }
}

Widget _wrap(
  Widget child,
  AppSettingsController settings, {
  FinanceService? finance,
}) {
  return withProviders(
    MaterialApp(
      locale: settings.locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: [
        const AppLocalizations(),
        ...GlobalMaterialLocalizations.delegates,
      ],
      home: child,
    ),
    settings: settings,
    finance: finance,
  );
}

void _noop() {}

void main() {
  group('QRSH-HOTFIX-001 regressions', () {
    testWidgets('QuickAddSheet creates an account and blocks empty account', (
      WidgetTester tester,
    ) async {
      final fixture = _HotfixFixture(demo: false, locale: 'en');
      await fixture.init();
      addTearDown(fixture.dispose);

      await tester.pumpWidget(
        _wrap(
          const Scaffold(body: QuickAddSheet()),
          fixture.settings,
          finance: fixture.service,
        ),
      );
      await tester.pumpAndSettle();

      final s = const AppStrings(Locale('en'));

      // Submitting without selecting an account shows validation snackbar.
      await tester.enterText(find.byType(TextField).first, '100');
      await tester.tap(find.text(s.add));
      await tester.pumpAndSettle();
      expect(find.text(s.selectAccountRequired), findsOneWidget);
      expect(fixture.service.transactions, isEmpty);

      // Creating an account via the dialog adds it and auto-selects it.
      await tester.tap(find.text(s.createAccount));
      await tester.pumpAndSettle();

      final dialogFields = find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextField),
      );
      await tester.enterText(dialogFields.at(0), 'Main Cash');
      await tester.enterText(dialogFields.at(1), '500');
      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text(s.add),
        ),
      );
      await tester.pumpAndSettle();

      expect(fixture.service.accounts.length, 1);
      expect(fixture.service.accounts.first.name, 'Main Cash');
      expect(
        fixture.service.accounts.first.openingBalance,
        const Money(50000, Currency.egp),
      );
      expect(find.text('Main Cash'), findsOneWidget);
    });

    testWidgets('MoneyPage displays demo totalBalance and live netWorth', (
      WidgetTester tester,
    ) async {
      final demoFixture = _HotfixFixture(demo: true, locale: 'en');
      await demoFixture.init();
      addTearDown(demoFixture.dispose);

      await tester.pumpWidget(
        _wrap(
          const MoneyPage(),
          demoFixture.settings,
          finance: demoFixture.service,
        ),
      );
      await tester.pumpAndSettle();

      final expectedDemo = demoFixture.service.demoValues(
        const Locale('en'),
        'EGP',
      )['totalBalance']!;
      expect(find.text(expectedDemo), findsOneWidget);

      // Release the demo database before opening the live one so only one
      // AppDatabase instance exists at a time.
      await tester.pumpWidget(const SizedBox.shrink());
      await demoFixture.dispose();

      final liveFixture = _HotfixFixture(demo: false, locale: 'en');
      await liveFixture.init();
      addTearDown(liveFixture.dispose);

      await liveFixture.service.createAccount(
        name: 'Wallet',
        type: AccountType.wallet,
        openingBalance: const Money(25000, Currency.egp),
      );

      await tester.pumpWidget(
        _wrap(
          const MoneyPage(),
          liveFixture.settings,
          finance: liveFixture.service,
        ),
      );
      await tester.pumpAndSettle();

      final expectedLive = AppFinanceFormat.money(
        const Money(25000, Currency.egp),
        locale: const Locale('en'),
        symbol: 'EGP',
      );
      expect(find.text(expectedLive), findsWidgets);
    });

    testWidgets('HomePage balance privacy toggle masks Net worth', (
      WidgetTester tester,
    ) async {
      final fixture = _HotfixFixture(demo: true, locale: 'en');
      await fixture.init();
      addTearDown(fixture.dispose);

      await tester.pumpWidget(
        _wrap(
          const HomePage(onOpenProfile: _noop, onOpenSettings: _noop),
          fixture.settings,
          finance: fixture.service,
        ),
      );
      await tester.pumpAndSettle();

      final expectedNetWorth = fixture.service.demoValues(
        const Locale('en'),
        'EGP',
      )['netWorth']!;
      // The hero and the assets tile carry the same figure, because nothing is
      // subtracted from assets: rent is a commitment, not a liability.
      expect(find.text(expectedNetWorth), findsNWidgets(2));

      await tester.tap(find.byIcon(Icons.visibility_off_outlined));
      await tester.pumpAndSettle();

      expect(find.text(expectedNetWorth), findsNothing);
      expect(find.text('••••••'), findsWidgets);
    });

    testWidgets('HomePage shows real-data hints instead of the demo prompt', (
      WidgetTester tester,
    ) async {
      final fixture = _HotfixFixture(demo: false, locale: 'en');
      await fixture.init();
      await fixture.service.createAccount(name: 'Cash', type: AccountType.cash);
      addTearDown(fixture.dispose);

      await tester.pumpWidget(
        _wrap(
          const HomePage(onOpenProfile: _noop, onOpenSettings: _noop),
          fixture.settings,
          finance: fixture.service,
        ),
      );
      await tester.pumpAndSettle();

      final s = const AppStrings(Locale('en'));
      expect(find.text(s.netWorthHint), findsOneWidget);
      // The journey card now states the real figure instead of a hint: one
      // account is 50 XP, and the card says how far that is from level two.
      expect(find.byKey(const ValueKey('home-xp-progress')), findsOneWidget);
      expect(find.text(s.xpProgress(50, 100)), findsOneWidget);
      expect(find.text(s.xpRemaining(50)), findsOneWidget);
      // No demonstration prompt, and no fixed progress bar pretending to be one.
      expect(find.text(s.demoHint), findsNothing);
      expect(find.byType(LinearProgressIndicator), findsNothing);
    });

    testWidgets('Home opens with the greeting and the real level, not a mock', (
      WidgetTester tester,
    ) async {
      final fixture = _HotfixFixture(demo: false, locale: 'en');
      await fixture.init();
      addTearDown(fixture.dispose);

      await tester.pumpWidget(
        _wrap(
          const HomePage(onOpenProfile: _noop, onOpenSettings: _noop),
          fixture.settings,
          finance: fixture.service,
        ),
      );
      await tester.pumpAndSettle();

      final s = const AppStrings(Locale('en'));
      expect(find.byKey(const ValueKey('home-greeting')), findsOneWidget);
      expect(find.text(s.greeting), findsOneWidget);
      // Nothing recorded: level one at zero XP, stated rather than dressed up.
      expect(find.text('${s.levelLabel(1)} \u00B7 0 XP'), findsOneWidget);
      expect(find.byKey(const ValueKey('home-journey-card')), findsOneWidget);
      // The mark is still the header, on the first screen after unlocking.
      expect(find.byKey(const ValueKey('app-header-mark')), findsOneWidget);
    });

    testWidgets(
      'Arabic QuickAdd localizes categories and parses Arabic digits',
      (WidgetTester tester) async {
        expect(AppFinanceFormat.parseMinorUnits('١٢٥٫٥٠'), 12550);

        final fixture = _HotfixFixture(demo: false, locale: 'ar');
        await fixture.init();
        addTearDown(fixture.dispose);

        await tester.pumpWidget(
          _wrap(
            const Scaffold(body: QuickAddSheet()),
            fixture.settings,
            finance: fixture.service,
          ),
        );
        await tester.pumpAndSettle();

        final s = const AppStrings(Locale('ar'));
        // The sheet opens on expense, so it offers the expense category and
        // not the categories that belong to other kinds of movement.
        expect(find.text(s.catExpense), findsOneWidget);
        expect(find.text(s.catIncome), findsNothing);
        expect(find.text(s.createAccount), findsOneWidget);
      },
    );

    testWidgets('SettingsPage renders RTL-safe version label', (
      WidgetTester tester,
    ) async {
      final fixture = _HotfixFixture(demo: false, locale: 'ar');
      await fixture.init();
      addTearDown(fixture.dispose);

      await tester.pumpWidget(_wrap(const SettingsPage(), fixture.settings));
      await tester.pumpAndSettle();

      final s = const AppStrings(Locale('ar'));
      expect(
        find.text('${s.version} \u200E${AppBuildInfo.versionLabel}'),
        findsOneWidget,
      );
    });
  });
}
