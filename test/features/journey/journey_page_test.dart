import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    as flutter_localizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qrsh/core/localization/app_localizations.dart';
import 'package:qrsh/features/finance/domain/entities/account.dart';
import 'package:qrsh/features/journey/presentation/journey_page.dart';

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
      home: const JourneyPage(),
    ),
    settings: f.settings,
    finance: f.service,
  );
}

void main() {
  group('JourneyPage gamification', () {
    late FinanceTestFixture f;

    setUp(() async {
      f = FinanceTestFixture.create();
      await f.settings.setDemoData(false);
    });

    tearDown(() async {
      await f.dispose();
    });

    testWidgets('shows empty progress before any XP event', (
      WidgetTester tester,
    ) async {
      await f.service.initialize();
      await tester.pumpWidget(_app(f));
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('journey-total-xp')), findsOneWidget);
      expect(find.text('0 XP'), findsOneWidget);
      expect(find.text('Level 1'), findsOneWidget);
      expect(find.text('Locked'), findsWidgets);
    });

    testWidgets('shows persisted XP, level and achievement state', (
      WidgetTester tester,
    ) async {
      await f.service.initialize();
      await f.service.createAccount(name: 'Cash', type: AccountType.cash);
      await f.service.addIncome(
        accountId: f.service.accounts.single.id,
        categoryId: 'cat-income',
        amountMinorUnits: 5000,
      );

      await tester.pumpWidget(_app(f));
      await tester.pumpAndSettle();

      expect(find.text('80 XP'), findsOneWidget);
      expect(find.text('Level 1'), findsOneWidget);

      expect(
        find.descendant(
          of: find.byKey(const ValueKey('achievement-account_opened')),
          matching: find.text('Unlocked'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('achievement-income_started')),
          matching: find.text('Unlocked'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('achievement-asset_added')),
          matching: find.text('Locked'),
        ),
        findsOneWidget,
      );
      expect(find.text('XP activity'), findsOneWidget);
      expect(find.text('First account created'), findsOneWidget);
    });
  });
}
