import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    as flutter_localizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qrsh/core/localization/app_localizations.dart';
import 'package:qrsh/features/shell/presentation/amount_keypad.dart';
import 'package:qrsh/features/shell/presentation/quick_add_sheet.dart';

import '../finance/support/finance_test_fixture.dart';
import '../../support/providers.dart';

/// The sheet has to fit one screen.
///
/// A keypad pushed the form past the bottom of the phone, which put the account
/// and the category below the fold. The fix was to stop scrolling and make the
/// layout compact, and this test is what keeps it that way: it opens the sheet
/// on a short screen and fails if anything needs scrolling or runs off the
/// edge.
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

/// A short phone: the smallest screen the app has to survive.
const Size _shortScreen = Size(360, 640);

Future<void> _openOnShortScreen(
  WidgetTester tester,
  FinanceTestFixture fixture,
) async {
  tester.view.physicalSize = _shortScreen;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(_host(fixture));
  await tester.pumpAndSettle();
  await tester.tap(find.text('open-sheet'));
  await tester.pumpAndSettle();
  expect(find.byType(QuickAddSheet), findsOneWidget);
}

Future<FinanceTestFixture> _fixture() async {
  final fixture = FinanceTestFixture.create();
  await fixture.settings.load();
  await fixture.seedAccount(
    id: 'acc-cash',
    name: 'Cash',
    openingMinorUnits: 100000,
  );
  await fixture.seedAccount(
    id: 'acc-bank',
    name: 'Bank',
    openingMinorUnits: 250000,
  );
  await fixture.service.initialize();
  return fixture;
}

/// Every one of these is on screen at once, or the test says which is not.
void _expectOnScreen(WidgetTester tester, List<(String, Finder)> widgets) {
  for (final (name, finder) in widgets) {
    expect(finder, findsOneWidget, reason: '$name is not on the sheet');
    final rect = tester.getRect(finder);
    expect(
      rect.top,
      greaterThanOrEqualTo(0),
      reason: '$name starts above the screen',
    );
    expect(
      rect.bottom,
      lessThanOrEqualTo(_shortScreen.height),
      reason: '$name runs past the bottom of the screen',
    );
  }
}

void main() {
  testWidgets('the whole entry fits one short screen without scrolling', (
    tester,
  ) async {
    final fixture = await _fixture();
    addTearDown(fixture.dispose);

    await _openOnShortScreen(tester, fixture);

    _expectOnScreen(tester, [
      ('the title', find.byKey(const ValueKey('quick-add-title'))),
      ('the amount', find.byKey(const ValueKey('quick-add-amount'))),
      ('the keypad', find.byType(AmountKeypad)),
      ('the keypad digits', find.byKey(const ValueKey('keypad-5'))),
      ('the type chips', find.text('Add expense')),
      ('the category row', find.text('Expense')),
      ('the account row', find.text('Cash')),
      ('the date', find.byKey(const ValueKey('quick-add-date'))),
      ('the notes', find.byKey(const ValueKey('quick-add-notes'))),
      ('Add', find.text('Add')),
      ('Close', find.text('Close')),
    ]);

    // Nothing vertical to scroll: everything above is already visible, and a
    // vertical scrollable would mean something is below the fold.
    final verticalScrollers = tester
        .widgetList<Scrollable>(find.byType(Scrollable))
        .where(
          (s) =>
              s.axisDirection == AxisDirection.down ||
              s.axisDirection == AxisDirection.up,
        );
    expect(verticalScrollers, isEmpty);

    // And the layout did not overflow: an overflow is drawn as a striped band
    // and thrown as an exception in debug.
    expect(tester.takeException(), isNull);
  });

  testWidgets('a transfer fits too, with its second account row', (
    tester,
  ) async {
    final fixture = await _fixture();
    addTearDown(fixture.dispose);

    await _openOnShortScreen(tester, fixture);
    // The six types are one sideways row on a short screen, so the third one
    // has to be scrolled to before it can be tapped.
    await tester.ensureVisible(find.text('Transfer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Transfer'));
    await tester.pumpAndSettle();

    // Two accounts: the one it leaves and the one it arrives in.
    expect(find.text('Cash'), findsNWidgets(2));

    _expectOnScreen(tester, [
      ('the keypad', find.byType(AmountKeypad)),
      ('the account row', find.text('Cash').first),
      ('the second account row', find.text('Cash').last),
      ('Add', find.text('Add')),
    ]);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the chips are above the keypad', (tester) async {
    final fixture = await _fixture();
    addTearDown(fixture.dispose);

    await _openOnShortScreen(tester, fixture);

    final chips = tester.getRect(find.text('Add expense')).top;
    final keypad = tester.getRect(find.byType(AmountKeypad)).top;
    expect(
      chips,
      lessThan(keypad),
      reason: 'the six types are the first decision, so they come first',
    );
  });
}
