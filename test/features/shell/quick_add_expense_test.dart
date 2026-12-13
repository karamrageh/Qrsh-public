import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    as flutter_localizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qrsh/core/localization/app_localizations.dart';
import 'package:qrsh/features/shell/presentation/quick_add_sheet.dart';

import '../finance/support/finance_test_fixture.dart';
import '../../support/providers.dart';

/// Host that opens the sheet as a real modal route, so the tests can observe
/// the sheet closing on success the way the app does it.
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

Future<FinanceTestFixture> _fixtureWithAccount() async {
  final fixture = FinanceTestFixture.create();
  await fixture.settings.load();
  // Seed before the first initialize: the service loads its state once, so an
  // account written afterwards would not appear in the sheet's chip list.
  await fixture.seedAccount(
    id: 'acc-cash',
    name: 'Cash',
    openingMinorUnits: 100000,
  );
  await fixture.service.initialize();
  return fixture;
}

Future<void> _openSheet(WidgetTester tester, FinanceTestFixture fixture) async {
  await tester.pumpWidget(_host(fixture));
  // Localization delegates resolve on a later frame; the app has no body
  // until they do.
  await tester.pumpAndSettle();
  await tester.tap(find.text('open-sheet'));
  await tester.pumpAndSettle();
  expect(find.byType(QuickAddSheet), findsOneWidget);
}

Future<void> _enterAmount(WidgetTester tester, String text) async {
  await tester.enterText(find.byKey(const ValueKey('quick-add-amount')), text);
  await tester.pump();
}

void main() {
  group('Quick add: expense', () {
    testWidgets('reports a missing account inline and records nothing', (
      WidgetTester tester,
    ) async {
      final fixture = await _fixtureWithAccount();
      addTearDown(fixture.dispose);

      await _openSheet(tester, fixture);
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();

      // The error belongs to the field, so it survives the next scroll and the
      // next keystroke instead of disappearing like a snackbar.
      expect(find.text('Create or select an account first'), findsOneWidget);
      expect(find.byType(QuickAddSheet), findsOneWidget);
      expect(await fixture.repository.getTransactions(), isEmpty);
    });

    testWidgets('reports a missing category inline', (
      WidgetTester tester,
    ) async {
      final fixture = await _fixtureWithAccount();
      addTearDown(fixture.dispose);

      await _openSheet(tester, fixture);
      await tester.tap(find.text('Cash'));
      await tester.pump();
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();

      expect(find.text('Select a category'), findsOneWidget);
      expect(await fixture.repository.getTransactions(), isEmpty);
    });

    testWidgets('rejects an empty or non-numeric amount', (
      WidgetTester tester,
    ) async {
      final fixture = await _fixtureWithAccount();
      addTearDown(fixture.dispose);

      await _openSheet(tester, fixture);
      await tester.tap(find.text('Cash'));
      await tester.pump();
      await tester.tap(find.text('Expense'));
      await tester.pump();

      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      expect(find.text('Enter a valid positive amount'), findsOneWidget);

      await _enterAmount(tester, 'abc');
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      expect(find.text('Enter a valid positive amount'), findsOneWidget);
      expect(await fixture.repository.getTransactions(), isEmpty);
    });

    testWidgets('clears the amount error once the user types', (
      WidgetTester tester,
    ) async {
      final fixture = await _fixtureWithAccount();
      addTearDown(fixture.dispose);

      await _openSheet(tester, fixture);
      await tester.tap(find.text('Cash'));
      await tester.pump();
      await tester.tap(find.text('Expense'));
      await tester.pump();
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      expect(find.text('Enter a valid positive amount'), findsOneWidget);

      await _enterAmount(tester, '1');
      expect(find.text('Enter a valid positive amount'), findsNothing);
    });

    testWidgets('defaults the date to today and cannot pick the future', (
      WidgetTester tester,
    ) async {
      final fixture = await _fixtureWithAccount();
      addTearDown(fixture.dispose);

      await _openSheet(tester, fixture);

      final today = DateTime.now();
      final iso =
          '${today.year.toString().padLeft(4, '0')}-'
          '${today.month.toString().padLeft(2, '0')}-'
          '${today.day.toString().padLeft(2, '0')}';
      expect(find.text(iso), findsOneWidget);

      await tester.ensureVisible(find.byKey(const ValueKey('quick-add-date')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('quick-add-date')));
      await tester.pumpAndSettle();

      final picker = tester.widget<DatePickerDialog>(
        find.byType(DatePickerDialog),
      );
      expect(
        DateUtils.isSameDay(picker.lastDate, today),
        isTrue,
        reason: 'a record of money already spent cannot be dated in the future',
      );
    });

    testWidgets('saves a valid expense with the chosen date and closes', (
      WidgetTester tester,
    ) async {
      final fixture = await _fixtureWithAccount();
      addTearDown(fixture.dispose);

      await _openSheet(tester, fixture);

      // The amount is set in the financial numeral face, not the body face.
      final amountField = tester.widget<TextField>(
        find.byKey(const ValueKey('quick-add-amount')),
      );
      expect(amountField.style?.fontSize, 20);
      expect(
        amountField.style?.fontFeatures,
        contains(const FontFeature.tabularFigures()),
        reason: 'money is set in tabular figures so digits line up',
      );

      await tester.tap(find.text('Cash'));
      await tester.pump();
      await tester.tap(find.text('Expense'));
      await tester.pump();
      await _enterAmount(tester, '250');
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();

      expect(find.byType(QuickAddSheet), findsNothing);

      final transactions = await fixture.repository.getTransactions();
      expect(transactions, hasLength(1));
      expect(transactions.single.signedAmount, -25000);
      expect(
        DateUtils.isSameDay(transactions.single.date, DateTime.now()),
        isTrue,
      );
    });

    testWidgets('records one expense when Add is tapped twice', (
      WidgetTester tester,
    ) async {
      final fixture = await _fixtureWithAccount();
      addTearDown(fixture.dispose);

      await _openSheet(tester, fixture);
      await tester.tap(find.text('Cash'));
      await tester.pump();
      await tester.tap(find.text('Expense'));
      await tester.pump();
      await _enterAmount(tester, '250');

      // An impatient double tap must not double-charge the ledger. The button
      // is disabled and _submit guards while the write is in flight; the write
      // itself is fast, so the assertion that matters is the record count.
      await tester.tap(find.text('Add'));
      await tester.tap(find.text('Add'), warnIfMissed: false);
      await tester.pumpAndSettle();

      expect(await fixture.repository.getTransactions(), hasLength(1));
    });

    testWidgets('names the problem when the account is gone', (
      WidgetTester tester,
    ) async {
      final fixture = await _fixtureWithAccount();
      addTearDown(fixture.dispose);

      await _openSheet(tester, fixture);
      await tester.tap(find.text('Cash'));
      await tester.pump();
      await tester.tap(find.text('Expense'));
      await tester.pump();
      await _enterAmount(tester, '250');

      // Deleted from another surface while the sheet sat open.
      await fixture.service.deleteAccount('acc-cash');

      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();

      expect(find.text('That account no longer exists'), findsOneWidget);
      expect(find.byType(QuickAddSheet), findsOneWidget);
      expect(await fixture.repository.getTransactions(), isEmpty);
    });

    testWidgets('surfaces a failed save inline and keeps the sheet open', (
      WidgetTester tester,
    ) async {
      final fixture = await _fixtureWithAccount();
      // The database is closed inside this test, so teardown may be a no-op.
      addTearDown(() async {
        try {
          await fixture.dispose();
        } catch (_) {
          // Closing an already-closed database is expected here.
        }
      });

      await _openSheet(tester, fixture);
      await tester.tap(find.text('Cash'));
      await tester.pump();
      await tester.tap(find.text('Expense'));
      await tester.pump();
      await _enterAmount(tester, '250');

      // Storage goes away between filling the form and submitting, which is
      // the failure the sheet has to survive without losing what was typed.
      await fixture.database.close();

      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('quick-add-error')), findsOneWidget);
      expect(find.byType(QuickAddSheet), findsOneWidget);
      // What the user typed is still there to retry with.
      expect(find.text('250'), findsOneWidget);
    });
  });
}
