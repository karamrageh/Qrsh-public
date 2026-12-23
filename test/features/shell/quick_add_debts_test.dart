import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    as flutter_localizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qrsh/core/localization/app_localizations.dart';
import 'package:qrsh/features/finance/domain/entities/account.dart';
import 'package:qrsh/features/finance/domain/entities/transaction.dart';
import 'package:qrsh/features/shell/presentation/quick_add_sheet.dart';

import '../finance/support/finance_test_fixture.dart';
import '../../support/providers.dart';

Widget _host(FinanceTestFixture fixture) {
  return withProviders(
    MaterialApp(
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        flutter_localizations.GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        AppLocalizations(),
      ],
      home: Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () => showModalBottomSheet<void>(
              context: context,
              isScrollControlled: true,
              builder: (_) => const QuickAddSheet(),
            ),
            child: const Text('open-sheet'),
          ),
        ),
      ),
    ),
    finance: fixture.service,
  );
}

/// One wallet, one bank account, one card debt and one loan.
Future<FinanceTestFixture> _fixtureWithAccounts() async {
  final fixture = FinanceTestFixture.create();
  await fixture.settings.load();
  await fixture.seedAccount(id: 'acc-cash', name: 'Cash');
  await fixture.seedAccount(
    id: 'acc-bank',
    name: 'Bank',
    type: AccountType.bank,
  );
  await fixture.seedAccount(
    id: 'acc-card',
    name: 'Card',
    kind: AccountKind.liability,
    type: AccountType.custom,
  );
  await fixture.seedAccount(
    id: 'acc-loan',
    name: 'Loan',
    kind: AccountKind.liability,
    type: AccountType.custom,
  );
  await fixture.service.initialize();
  return fixture;
}

Future<void> _openSheet(WidgetTester tester, FinanceTestFixture fixture) async {
  // A phone, not the 800x600 default: the sheet now carries its own keypad and
  // is taller than the test's stand-in screen was.
  tester.view.physicalSize = const Size(430, 932);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(_host(fixture));
  await tester.pumpAndSettle();
  await tester.tap(find.text('open-sheet'));
  await tester.pumpAndSettle();
  expect(find.byType(QuickAddSheet), findsOneWidget);
}

Future<void> _switchTo(WidgetTester tester, String operation) async {
  await _tapInSheet(tester, find.text(operation));
  await tester.pump();
}

/// Types [text] on the sheet's own keypad, one tap per character.
Future<void> _enterAmount(WidgetTester tester, String text) async {
  for (final ch in text.split('')) {
    final key = ch == '.' ? 'keypad-separator' : 'keypad-$ch';
    await tester.tap(find.byKey(ValueKey(key)));
    await tester.pump();
  }
}

/// Taps something inside the sheet, scrolling it into view first.
///
/// The sheet is taller than a phone now that it carries its own keypad, so the
/// chips and fields below the keypad are reached by scrolling, exactly as a
/// person reaches them.
Future<void> _tapInSheet(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pump();
}

void main() {
  group('Quick add: debts', () {
    testWidgets('a transfer offers asset accounts only', (
      WidgetTester tester,
    ) async {
      final fixture = await _fixtureWithAccounts();
      addTearDown(fixture.dispose);

      await _openSheet(tester, fixture);
      await _switchTo(tester, 'Transfer');

      // Cash and Bank appear twice: once as the primary account, once as the
      // counterpart. The card and the loan appear nowhere.
      expect(find.text('Cash'), findsNWidgets(2));
      expect(find.text('Bank'), findsNWidgets(2));
      expect(find.text('Card'), findsNothing);
      expect(find.text('Loan'), findsNothing);
    });

    testWidgets('borrowing offers liability accounts as the other side', (
      WidgetTester tester,
    ) async {
      final fixture = await _fixtureWithAccounts();
      addTearDown(fixture.dispose);

      await _openSheet(tester, fixture);
      await _switchTo(tester, 'Borrowing');

      expect(find.text('Card'), findsOneWidget);
      expect(find.text('Loan'), findsOneWidget);
      // The wallet is a valid place for the money to land, not a valid debt.
      expect(find.text('Cash'), findsOneWidget);
    });

    testWidgets('reports a missing counterpart inline', (
      WidgetTester tester,
    ) async {
      final fixture = await _fixtureWithAccounts();
      addTearDown(fixture.dispose);

      await _openSheet(tester, fixture);
      await _switchTo(tester, 'Borrowing');
      await _tapInSheet(tester, find.text('Cash'));
      await tester.pump();
      await _enterAmount(tester, '1000');
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();

      expect(find.text('Select a counterpart account first'), findsOneWidget);
      expect(await fixture.repository.getTransactions(), isEmpty);
    });

    testWidgets('refuses the same account on both sides', (
      WidgetTester tester,
    ) async {
      final fixture = await _fixtureWithAccounts();
      addTearDown(fixture.dispose);

      await _openSheet(tester, fixture);
      await _switchTo(tester, 'Transfer');
      await _tapInSheet(tester, find.text('Cash').first);
      await tester.pump();
      // Both sides are Cash: the same chip, tapped on each field.
      await _tapInSheet(tester, find.text('Cash').last);
      await tester.pump();
      await _enterAmount(tester, '500');
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();

      expect(
        find.text('Source and counterpart accounts must differ'),
        findsOneWidget,
      );
      expect(await fixture.repository.getTransactions(), isEmpty);
    });

    testWidgets('records a borrowing against the chosen liability', (
      WidgetTester tester,
    ) async {
      final fixture = await _fixtureWithAccounts();
      addTearDown(fixture.dispose);

      await _openSheet(tester, fixture);
      await _switchTo(tester, 'Borrowing');
      await _tapInSheet(tester, find.text('Cash'));
      await tester.pump();
      await _tapInSheet(tester, find.text('Loan'));
      await tester.pump();
      await _enterAmount(tester, '2500');
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();

      expect(find.byType(QuickAddSheet), findsNothing);
      // Borrowing writes both legs: the money arriving in the wallet and the
      // debt appearing on the loan.
      final transactions = await fixture.repository.getTransactions();
      expect(transactions, hasLength(2));
      expect(
        transactions.every((t) => t.type == TransactionType.borrowing),
        isTrue,
      );
      expect(transactions.map((t) => t.accountId).toSet(), {
        'acc-cash',
        'acc-loan',
      });
    });
  });
}
