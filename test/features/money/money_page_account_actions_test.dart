import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    as flutter_localizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qrsh/core/localization/app_localizations.dart';
import 'package:qrsh/features/money/presentation/money_page.dart';

import '../finance/support/finance_test_fixture.dart';
import '../../support/providers.dart';

Widget _app(FinanceTestFixture f) {
  return withProviders(
    MaterialApp(
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        flutter_localizations.GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        AppLocalizations(),
      ],
      home: const MoneyPage(),
    ),
    settings: f.settings,
    finance: f.service,
  );
}

void main() {
  group('MoneyPage account actions', () {
    late FinanceTestFixture f;

    setUp(() async {
      f = FinanceTestFixture.create();
      await f.settings.setDemoData(false);
    });

    tearDown(() async {
      await f.dispose();
    });

    testWidgets('archive moves an account to the archived section', (
      WidgetTester tester,
    ) async {
      await f.seedAccount(id: 'a1', openingMinorUnits: 5000);
      await f.service.initialize();

      await tester.pumpWidget(_app(f));
      await tester.pumpAndSettle();
      expect(find.text('Cash'), findsNWidgets(2)); // name and its type label

      // The screen grew a halves row above the accounts; the menu is still
      // there, it just needs scrolling into view on the test viewport.
      final menu = find.byKey(const ValueKey('account-menu-a1'));
      await tester.ensureVisible(menu);
      await tester.pumpAndSettle();
      await tester.tap(menu);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Archive account'));
      await tester.pumpAndSettle();

      expect(f.service.accounts.single.archived, isTrue);
      expect(find.text('Archived accounts'), findsWidgets);
      // The row still says which part of the tree the balance belongs to.
      expect(
        tester.widget<Text>(find.byKey(const ValueKey('account-kind-a1'))).data,
        'Archived accounts · Cash',
      );
    });

    testWidgets('every account row states which part of the tree it is', (
      WidgetTester tester,
    ) async {
      await f.seedAccount(id: 'a1');
      await f.service.initialize();

      await tester.pumpWidget(_app(f));
      await tester.pumpAndSettle();

      final kind = tester.widget<Text>(
        find.byKey(const ValueKey('account-kind-a1')),
      );
      expect(kind.data, 'Cash');
    });

    testWidgets('delete is blocked by history and offers archive', (
      WidgetTester tester,
    ) async {
      await f.seedAccount(id: 'a1');
      await f.service.initialize();
      await f.service.addIncome(
        accountId: 'a1',
        categoryId: 'cat-income',
        amountMinorUnits: 1000,
      );

      await tester.pumpWidget(_app(f));
      await tester.pumpAndSettle();

      // The screen grew a halves row above the accounts; the menu is still
      // there, it just needs scrolling into view on the test viewport.
      final menu = find.byKey(const ValueKey('account-menu-a1'));
      await tester.ensureVisible(menu);
      await tester.pumpAndSettle();
      await tester.tap(menu);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete account'));
      await tester.pumpAndSettle();

      expect(find.text('Archive required'), findsOneWidget);
      expect(find.textContaining('referenced by 1'), findsOneWidget);

      await tester.tap(find.text('Archive instead'));
      await tester.pumpAndSettle();

      expect(f.service.accounts.single.archived, isTrue);
      expect(f.service.transactions, hasLength(1));
    });
  });
}
