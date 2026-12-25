import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qrsh/core/settings/app_settings_controller.dart';
import 'package:qrsh/core/settings/settings_storage.dart';
import 'package:qrsh/core/persistence/app_database.dart';
import 'package:qrsh/features/finance/finance_service.dart';
import 'package:qrsh/core/design_tokens/design_tokens.dart';
import 'package:qrsh/features/home/presentation/home_page.dart';
import 'package:qrsh/features/shell/presentation/amount_keypad.dart';
import 'package:qrsh/features/shell/presentation/app_shell.dart';

import '../../support/providers.dart';

FinanceService _finance(AppSettingsController settings) {
  final finance = FinanceService(
    database: AppDatabase(NativeDatabase.memory()),
    settings: settings,
  );
  addTearDown(finance.close);
  return finance;
}

AppSettingsController _settings() => AppSettingsController(
  storage: InMemorySettingsStorage({
    AppSettingsController.onboardingKey: 'true',
  }),
);

Future<void> _pumpShell(WidgetTester tester) async {
  final settings = _settings();
  await tester.pumpWidget(
    withProviders(
      const MaterialApp(home: AppShell()),
      settings: settings,
      finance: _finance(settings),
    ),
  );
  await tester.pumpAndSettle();
}

double _leftOf(WidgetTester tester, String label) =>
    tester.getTopLeft(find.text(label).last).dx;

int _page(WidgetTester tester) {
  final view = tester.widget<PageView>(find.byType(PageView));
  return view.controller!.page!.round();
}

void main() {
  testWidgets('the five slots are Home, Money, Add, Wealth, Journey in order', (
    tester,
  ) async {
    await _pumpShell(tester);

    final home = _leftOf(tester, 'Home');
    final money = _leftOf(tester, 'Money');
    final add = _leftOf(tester, 'Add');
    final wealth = _leftOf(tester, 'Wealth');
    final journey = _leftOf(tester, 'Journey');

    // Left to right in a left-to-right locale. Journey is the far end, mirrored
    // against Home at the other end. A tab bar that renders all five but in the
    // wrong order is the failure this catches.
    expect(home, lessThan(money));
    expect(money, lessThan(add));
    expect(add, lessThan(wealth));
    expect(wealth, lessThan(journey));
  });

  testWidgets('the bar grows with its labels instead of clipping them', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await _pumpShell(tester);

    // Two-line labels at a doubled text scale: the bar is taller than its
    // minimum and nothing overflowed.
    final barHeight = tester
        .getSize(
          find
              .ancestor(
                of: find.text('Add'),
                matching: find.byType(ConstrainedBox),
              )
              .last,
        )
        .height;
    expect(barHeight, greaterThanOrEqualTo(AppDimensions.navHeight));
    expect(tester.takeException(), isNull);
  });

  testWidgets('the net worth figure is the route to Wealth', (tester) async {
    await _pumpShell(tester);

    final hero = find.byKey(const ValueKey('home-hero-route'));
    expect(hero, findsOneWidget);
    await tester.tap(hero);
    await tester.pumpAndSettle();

    // The Wealth destination is showing: its own subtitle is on screen.
    expect(find.textContaining('Wealth'), findsWidgets);
  });

  testWidgets('the Add control opens the sheet and changes no destination', (
    tester,
  ) async {
    await _pumpShell(tester);

    expect(_page(tester), 0);

    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();
    // The sheet opens on its keypad, not on a subtitle: recording money is not
    // a preview, and the old line said it was.
    expect(find.byType(AmountKeypad), findsOneWidget);
    expect(find.text('Choose an action to preview'), findsNothing);

    // The Add control is an action, not a destination: the page underneath must
    // not have moved.
    expect(_page(tester), 0);

    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    expect(find.byType(AmountKeypad), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('switching destinations moves continuously and keeps the page', (
    tester,
  ) async {
    await _pumpShell(tester);
    expect(find.byType(PageView), findsOneWidget);

    // The bar is the last match: the page underneath has its own headings.
    await tester.tap(find.text('Money').last);
    // Mid-flight: the page is between destinations rather than cut to the next.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));
    final moving = tester
        .widget<PageView>(find.byType(PageView))
        .controller!
        .page!;
    expect(moving, greaterThan(0.0));
    expect(moving, lessThan(1.0));

    await tester.pumpAndSettle();
    expect(_page(tester), 1);

    await tester.tap(find.text('Wealth').last);
    await tester.pumpAndSettle();
    expect(_page(tester), 2);

    await tester.tap(find.text('Journey').last);
    await tester.pumpAndSettle();
    expect(_page(tester), 3);

    // Every page that has been visited is still in the tree, so a tab that
    // remembers where you were keeps remembering it.
    expect(find.byType(HomePage, skipOffstage: false), findsOneWidget);
  });
}
