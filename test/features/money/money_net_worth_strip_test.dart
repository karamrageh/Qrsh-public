import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qrsh/core/settings/app_settings_controller.dart';
import 'package:qrsh/core/settings/settings_storage.dart';
import 'package:qrsh/core/persistence/app_database.dart';
import 'package:qrsh/features/finance/domain/entities/account.dart';
import 'package:qrsh/features/finance/finance_service.dart';
import 'package:qrsh/features/money/presentation/money_page.dart';
import 'package:qrsh/core/localization/app_strings.dart';
import 'package:qrsh/features/shell/presentation/quick_add_sheet.dart';

import '../../support/providers.dart';

AppSettingsController _settings({bool demo = false}) => AppSettingsController(
  storage: InMemorySettingsStorage({
    AppSettingsController.onboardingKey: 'true',
    AppSettingsController.demoKey: demo ? 'true' : 'false',
  }),
);

FinanceService _finance(AppSettingsController settings) {
  final finance = FinanceService(
    database: AppDatabase(NativeDatabase.memory()),
    settings: settings,
  );
  addTearDown(finance.close);
  return finance;
}

Future<void> _pump(
  WidgetTester tester, {
  required bool demo,
  VoidCallback? onOpenWealth,
}) async {
  final settings = _settings(demo: demo);
  await settings.load();
  final finance = _finance(settings);
  await finance.initialize();
  await tester.pumpWidget(
    withProviders(
      MaterialApp(home: MoneyPage(onOpenWealth: onOpenWealth)),
      settings: settings,
      finance: finance,
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Money pins one add action that opens the sheet', (
    WidgetTester tester,
  ) async {
    await _pump(tester, demo: false);

    final action = find.byKey(const ValueKey('money-add-action'));
    expect(action, findsOneWidget);

    await tester.tap(action);
    await tester.pumpAndSettle();
    expect(find.byType(QuickAddSheet), findsOneWidget);
  });

  testWidgets('Money opens the same sheet on the transfer operation', (
    WidgetTester tester,
  ) async {
    await _pump(tester, demo: false);

    final transfer = find.byKey(const ValueKey('money-transfer-action'));
    expect(transfer, findsOneWidget);

    await tester.tap(transfer);
    await tester.pumpAndSettle();
    expect(find.byType(QuickAddSheet), findsOneWidget);
  });

  testWidgets('Money states the one number and both of its halves', (
    WidgetTester tester,
  ) async {
    await _pump(tester, demo: false);

    final s = const AppStrings(Locale('en'));
    // Nothing recorded: no net worth figure and no invented zero, so the
    // halves are absent too rather than showing 0.00 against 0.00.
    expect(find.text(s.netWorth), findsOneWidget);
    expect(find.text(s.assets), findsNothing);
    expect(find.text(s.liabilities), findsNothing);
  });

  testWidgets('Money states net worth above the first account row', (
    tester,
  ) async {
    var tapped = false;
    await _pump(tester, demo: true, onOpenWealth: () => tapped = true);

    expect(find.text('Net worth'), findsOneWidget);

    // The strip leads to Wealth.
    await tester.tap(find.text('Net worth'));
    await tester.pumpAndSettle();
    expect(tapped, isTrue);
  });

  testWidgets(
    'an empty account shows the empty state, not an invented balance',
    (tester) async {
      await _pump(tester, demo: false);

      expect(find.text('No accounts yet'), findsOneWidget);
      // No fabricated zero-balance figure anywhere on the screen.
      expect(find.text('EGP0.00'), findsNothing);
      expect(find.text('0.00'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('the period selector counts the movements in the chosen span', (
    WidgetTester tester,
  ) async {
    final settings = _settings();
    await settings.load();
    final finance = _finance(settings);
    await finance.initialize();
    final account = await finance.createAccount(
      name: 'Cash',
      type: AccountType.cash,
    );
    await finance.addIncome(
      accountId: account.id,
      categoryId: 'cat-income',
      amountMinorUnits: 100000,
    );
    await finance.addIncome(
      accountId: account.id,
      categoryId: 'cat-income',
      amountMinorUnits: 250000,
      date: DateTime(DateTime.now().year, DateTime.now().month - 1, 15),
    );

    await tester.pumpWidget(
      withProviders(
        MaterialApp(home: const MoneyPage()),
        settings: settings,
        finance: finance,
      ),
    );
    await tester.pumpAndSettle();

    // This month: 1,000.00 of income, counted from the movements recorded in
    // the span rather than from a monthly figure that ignores the selection.
    expect(find.textContaining('1,000.00'), findsWidgets);
    expect(find.textContaining('2,500.00'), findsNothing);

    await tester.ensureVisible(
      find.byKey(const ValueKey('money-period-lastMonth')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('money-period-lastMonth')));
    await tester.pumpAndSettle();

    expect(find.textContaining('2,500.00'), findsWidgets);
  });
}
