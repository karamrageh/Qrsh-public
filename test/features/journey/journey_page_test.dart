import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:drift/native.dart';
import 'package:flutter_localizations/flutter_localizations.dart' as fl;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qrsh/core/localization/app_localizations.dart';
import 'package:qrsh/core/persistence/app_database.dart';
import 'package:qrsh/core/settings/app_settings_controller.dart';
import 'package:qrsh/core/settings/settings_storage.dart';
import 'package:qrsh/features/finance/domain/entities/account.dart';
import 'package:qrsh/features/finance/domain/entities/money.dart';
import 'package:qrsh/features/finance/finance_service.dart';
import 'package:qrsh/features/journey/presentation/journey_page.dart';
import 'package:qrsh/features/shell/presentation/quick_add_sheet.dart';

import '../../support/providers.dart';

AppSettingsController _settings({bool demo = false}) => AppSettingsController(
  storage: InMemorySettingsStorage({
    AppSettingsController.localeKey: 'en',
    AppSettingsController.onboardingKey: 'true',
    AppSettingsController.demoKey: demo ? 'true' : 'false',
  }),
);

Widget _app({VoidCallback? onOpenWealth, VoidCallback? onOpenMoney}) =>
    MaterialApp(
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        fl.GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        AppLocalizations(),
      ],
      home: JourneyPage(onOpenWealth: onOpenWealth, onOpenMoney: onOpenMoney),
    );

Future<FinanceService> _pump(
  WidgetTester tester, {
  bool demo = false,
  VoidCallback? onOpenWealth,
  VoidCallback? onOpenMoney,
}) async {
  final settings = _settings(demo: demo);
  await settings.load();
  final finance = FinanceService(
    database: AppDatabase(NativeDatabase.memory()),
    settings: settings,
  );
  addTearDown(finance.close);
  await finance.initialize();
  await tester.pumpWidget(
    withProviders(
      _app(onOpenWealth: onOpenWealth, onOpenMoney: onOpenMoney),
      settings: settings,
      finance: finance,
    ),
  );
  await tester.pumpAndSettle();
  return finance;
}

void main() {
  testWidgets('day 0 states the missing reading and offers the action', (
    tester,
  ) async {
    await _pump(tester);

    expect(find.byKey(const ValueKey('journey-change-empty')), findsOneWidget);
    expect(find.text('Your first reading is not recorded yet'), findsOneWidget);
    expect(find.text('0 of 1'), findsOneWidget);
    // No invented zero anywhere.
    expect(find.textContaining('0.00'), findsNothing);
  });

  testWidgets('the empty state opens Quick Add', (tester) async {
    await _pump(tester);

    await tester.tap(find.byKey(const ValueKey('journey-record-first')));
    await tester.pumpAndSettle();
    expect(find.byType(QuickAddSheet), findsOneWidget);
  });

  testWidgets('no score and no level anywhere on the screen', (tester) async {
    await _pump(tester);

    for (final text
        in tester
            .widgetList<Text>(find.byType(Text))
            .map((t) => t.data ?? '')
            .where((t) => t.isNotEmpty)) {
      expect(text.toLowerCase().contains('xp'), isFalse, reason: text);
      expect(text.toLowerCase().contains('level'), isFalse, reason: text);
    }
  });

  testWidgets('the stage block carries a denominator, not a tick', (
    tester,
  ) async {
    final finance = await _pump(tester);
    await finance.createAccount(name: 'Cash', type: AccountType.cash);
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('journey-stage')), findsOneWidget);
    expect(find.byKey(const ValueKey('journey-stage-numbers')), findsOneWidget);
    expect(find.textContaining('of'), findsWidgets);
  });

  testWidgets('the stage card opens the five-stage sheet', (tester) async {
    await _pump(tester);

    await tester.tap(find.byKey(const ValueKey('journey-stage')));
    await tester.pumpAndSettle();
    expect(find.text('Stage'), findsWidgets);
    expect(find.text('one account and one transaction'), findsWidgets);
  });

  testWidgets('the change block leads to Wealth', (tester) async {
    var opened = false;
    final finance = await _pump(tester, onOpenWealth: () => opened = true);
    await finance.createAccount(
      name: 'Cash',
      type: AccountType.cash,
      openingBalance: const Money(100000, Currency.egp),
    );
    await tester.pumpAndSettle();

    // One reading: the first-reading card, which still leads to the trend.
    final card = find.byKey(const ValueKey('journey-change-first'));
    expect(card, findsOneWidget);
    await tester.tap(card);
    await tester.pumpAndSettle();
    expect(opened, isTrue);
  });

  testWidgets('demo mode counts for nothing and the record stays empty', (
    tester,
  ) async {
    await _pump(tester, demo: true);

    expect(find.byKey(const ValueKey('journey-change-empty')), findsOneWidget);
    expect(find.byKey(const ValueKey('journey-streak-none')), findsOneWidget);
  });

  testWidgets('a recorded day shows a streak and a week cell', (tester) async {
    final finance = await _pump(tester);
    final account = await finance.createAccount(
      name: 'Cash',
      type: AccountType.cash,
    );
    await finance.addIncome(
      accountId: account.id,
      categoryId: 'cat-income',
      amountMinorUnits: 100000,
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('journey-streak')), findsOneWidget);
    expect(find.textContaining('days in a row'), findsOneWidget);
  });
}
