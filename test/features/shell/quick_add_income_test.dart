import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    as flutter_localizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qrsh/core/localization/app_localizations.dart';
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

Future<FinanceTestFixture> _fixtureWithAccount() async {
  final fixture = FinanceTestFixture.create();
  await fixture.settings.load();
  await fixture.seedAccount(
    id: 'acc-cash',
    name: 'Cash',
    openingMinorUnits: 100000,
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
  group('Quick add: income', () {
    testWidgets('offers income categories and not expense ones', (
      WidgetTester tester,
    ) async {
      final fixture = await _fixtureWithAccount();
      addTearDown(fixture.dispose);

      await _openSheet(tester, fixture);
      // Opens on expense: the expense category is offered, income is not.
      expect(find.text('Expense'), findsOneWidget);
      expect(find.text('Income'), findsNothing);

      await _switchTo(tester, 'Add income');
      expect(find.text('Income'), findsOneWidget);
      expect(find.text('Expense'), findsNothing);
    });

    testWidgets('names the direction of the money on the account field', (
      WidgetTester tester,
    ) async {
      final fixture = await _fixtureWithAccount();
      addTearDown(fixture.dispose);

      await _openSheet(tester, fixture);
      expect(find.text('Paid from'), findsOneWidget);

      await _switchTo(tester, 'Add income');
      expect(find.text('Received into'), findsOneWidget);
      expect(find.text('Paid from'), findsNothing);
    });

    testWidgets('drops the expense category when the operation changes', (
      WidgetTester tester,
    ) async {
      final fixture = await _fixtureWithAccount();
      addTearDown(fixture.dispose);

      await _openSheet(tester, fixture);
      await _tapInSheet(tester, find.text('Cash'));
      await tester.pump();
      await _tapInSheet(tester, find.text('Expense'));
      await tester.pump();

      await _switchTo(tester, 'Add income');
      await _enterAmount(tester, '250');
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();

      // The old selection is gone, so the sheet asks for a category again
      // instead of filing income under the expense category.
      expect(find.text('Select a category'), findsOneWidget);
      expect(await fixture.repository.getTransactions(), isEmpty);
    });

    testWidgets('saves income with its category and today, then closes', (
      WidgetTester tester,
    ) async {
      final fixture = await _fixtureWithAccount();
      addTearDown(fixture.dispose);

      await _openSheet(tester, fixture);
      await _switchTo(tester, 'Add income');
      await _tapInSheet(tester, find.text('Cash'));
      await tester.pump();
      await _tapInSheet(tester, find.text('Income'));
      await tester.pump();
      await _enterAmount(tester, '5000');
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();

      expect(find.byType(QuickAddSheet), findsNothing);

      final transactions = await fixture.repository.getTransactions();
      expect(transactions, hasLength(1));
      final saved = transactions.single;
      expect(saved.type, TransactionType.income);
      expect(saved.signedAmount, 500000);
      expect(saved.categoryId, 'cat-income');
      expect(DateUtils.isSameDay(saved.date, DateTime.now()), isTrue);
    });

    testWidgets('cannot date income in the future either', (
      WidgetTester tester,
    ) async {
      final fixture = await _fixtureWithAccount();
      addTearDown(fixture.dispose);

      await _openSheet(tester, fixture);
      await _switchTo(tester, 'Add income');
      await tester.ensureVisible(find.byKey(const ValueKey('quick-add-date')));
      await tester.pumpAndSettle();
      await _tapInSheet(tester, find.byKey(const ValueKey('quick-add-date')));
      await tester.pumpAndSettle();

      final picker = tester.widget<DatePickerDialog>(
        find.byType(DatePickerDialog),
      );
      expect(DateUtils.isSameDay(picker.lastDate, DateTime.now()), isTrue);
    });

    testWidgets('a transfer asks for accounts and no category', (
      WidgetTester tester,
    ) async {
      final fixture = await _fixtureWithAccount();
      addTearDown(fixture.dispose);

      await _openSheet(tester, fixture);
      await _switchTo(tester, 'Transfer');

      // Transfers carry no category in the ledger, so the field is not shown
      // and does not block the entry.
      expect(find.text('Category'), findsNothing);
      expect(find.text('Counterpart account'), findsOneWidget);
    });
  });
}
