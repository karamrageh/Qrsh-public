import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    as flutter_localizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qrsh/core/localization/app_localizations.dart';
import 'package:qrsh/features/finance/domain/entities/asset.dart';
import 'package:qrsh/features/finance/domain/entities/money.dart';
import 'package:qrsh/features/finance/domain/entities/net_worth_snapshot.dart';
import 'package:qrsh/features/wealth/presentation/wealth_page.dart';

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
      home: const WealthPage(),
    ),
    settings: f.settings,
    finance: f.service,
  );
}

void main() {
  group('WealthPage assets', () {
    late FinanceTestFixture f;

    setUp(() async {
      f = FinanceTestFixture.create();
      await f.settings.setDemoData(false);
    });

    tearDown(() async {
      await f.dispose();
    });

    testWidgets('adds an asset through the asset dialog', (
      WidgetTester tester,
    ) async {
      await f.service.initialize();
      await tester.pumpWidget(_app(f));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Add asset'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add asset'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const ValueKey('asset-name-field')),
        'Gold bar',
      );
      await tester.enterText(
        find.byKey(const ValueKey('asset-quantity-field')),
        '50',
      );
      await tester.enterText(
        find.byKey(const ValueKey('asset-unit-field')),
        'gram',
      );
      await tester.enterText(
        find.byKey(const ValueKey('asset-cost-field')),
        '1200',
      );
      await tester.tap(find.byKey(const ValueKey('asset-save-button')));
      await tester.pumpAndSettle();

      expect(f.service.assets, hasLength(1));
      final asset = f.service.assets.single;
      expect(asset.name, 'Gold bar');
      expect(asset.quantityScaled, 500000);
      expect(asset.unit, 'gram');
      expect(asset.purchaseCost, const Money(120000, Currency.egp));
      expect(find.text('Gold bar'), findsOneWidget);
      expect(find.textContaining('50 gram'), findsOneWidget);
    });

    testWidgets('a failure to save stays in the dialog, not in a snackbar', (
      WidgetTester tester,
    ) async {
      await f.service.initialize();
      await tester.pumpWidget(_app(f));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Add asset'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add asset'));
      await tester.pumpAndSettle();

      // Nothing filled in: the dialog has to say what is missing, where the
      // user is looking, and stay open with what they typed.
      await tester.tap(find.byKey(const ValueKey('asset-save-button')));
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('asset-form-error')), findsOneWidget);
      expect(find.byType(SnackBar), findsNothing);
      expect(find.byKey(const ValueKey('asset-name-field')), findsOneWidget);
    });

    testWidgets('records a valuation and updates current value', (
      WidgetTester tester,
    ) async {
      await f.service.initialize();
      final asset = await f.service.createAsset(
        name: 'Gold bar',
        type: AssetType.gold,
        quantityScaled: 500000,
        unit: 'gram',
        purchaseCost: const Money(100000, Currency.egp),
        purchaseDate: DateTime(2026, 1, 1),
      );

      await tester.pumpWidget(_app(f));
      await tester.pumpAndSettle();

      await tester.ensureVisible(
        find.byKey(ValueKey('asset-menu-${asset.id}')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(ValueKey('asset-menu-${asset.id}')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Record valuation'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const ValueKey('valuation-value-field')),
        '1500',
      );
      await tester.tap(find.byKey(const ValueKey('valuation-save-button')));
      await tester.pumpAndSettle();

      expect(f.service.valuationsForAsset(asset.id), hasLength(1));
      expect(
        f.service.currentValueOf(f.service.assets.single),
        const Money(150000, Currency.egp),
      );
      expect(find.textContaining('1,500.00'), findsWidgets);
      // The row now says when the value was last set, from the valuation it
      // just recorded, instead of leaving the date to the user's memory.
      expect(find.textContaining('Last updated:'), findsOneWidget);
    });

    testWidgets('the growth card says what it can and cannot tell you', (
      WidgetTester tester,
    ) async {
      await f.service.initialize();
      final asset = await f.service.createAsset(
        name: 'Gold bar',
        type: AssetType.gold,
        quantityScaled: 500000,
        unit: 'gram',
        purchaseCost: const Money(4000000, Currency.egp),
        purchaseDate: DateTime(2026, 1, 1),
      );
      await tester.pumpWidget(_app(f));
      await tester.pumpAndSettle();

      // Nothing valued yet: a sentence, not a zero.
      expect(find.byKey(const ValueKey('growth-no-basis')), findsOneWidget);
      expect(find.byKey(const ValueKey('growth-direction')), findsNothing);

      await f.service.recordValuation(
        assetId: asset.id,
        value: const Money(4600000, Currency.egp),
        valuedAt: DateTime(2026, 3, 1),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('growth-no-basis')), findsNothing);
      expect(find.text('You put in'), findsOneWidget);
      expect(find.text('Worth now'), findsOneWidget);
      final direction = tester.widget<Text>(
        find.byKey(const ValueKey('growth-direction')),
      );
      expect(direction.data, contains('Growing'));
      expect(direction.data, contains('6,000'));
    });

    testWidgets('records a contribution from the asset menu', (
      WidgetTester tester,
    ) async {
      await f.service.initialize();
      final asset = await f.service.createAsset(
        name: 'Gold bar',
        type: AssetType.gold,
        quantityScaled: 500000,
        unit: 'gram',
        purchaseCost: const Money(4000000, Currency.egp),
        purchaseDate: DateTime(2026, 1, 1),
      );
      await tester.pumpWidget(_app(f));
      await tester.pumpAndSettle();

      await tester.ensureVisible(
        find.byKey(ValueKey('asset-menu-${asset.id}')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(ValueKey('asset-menu-${asset.id}')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Record contribution'));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('contribution-amount-field')),
        findsOneWidget,
      );

      await tester.enterText(
        find.byKey(const ValueKey('contribution-amount-field')),
        '500',
      );
      await tester.ensureVisible(
        find.byKey(const ValueKey('contribution-save-button')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save').last);
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('contribution-form-error')),
        findsNothing,
      );

      expect(f.service.contributionsForAsset(asset.id), hasLength(1));
      expect(
        f.service.contributionsForAsset(asset.id).single.amount.amount,
        50000,
      );
    });

    testWidgets('asset menu uses imperative labels and distinct summaries', (
      WidgetTester tester,
    ) async {
      await f.service.initialize();
      final asset = await f.service.createAsset(
        name: 'Gold bar',
        type: AssetType.gold,
        quantityScaled: 500000,
        unit: 'gram',
        purchaseCost: const Money(100000, Currency.egp),
        purchaseDate: DateTime(2026, 1, 1),
      );

      await tester.pumpWidget(_app(f));
      await tester.pumpAndSettle();

      expect(find.text('Total assets'), findsOneWidget);
      // One section header, and no second restatement inside a summary card:
      // the duplicate block that repeated assets and liabilities is gone.
      expect(find.text('Asset holdings'), findsOneWidget);
      expect(find.text('Assets'), findsNothing);

      await tester.ensureVisible(
        find.byKey(ValueKey('asset-menu-${asset.id}')),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(
        find.byKey(ValueKey('asset-menu-${asset.id}')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(ValueKey('asset-menu-${asset.id}')));
      await tester.pumpAndSettle();
      // The menu is longer now that contributions are recorded from it, so the
      // last items may need scrolling into view before they can be tapped.
      await tester.ensureVisible(find.text('Archive asset'));
      await tester.pumpAndSettle();
      expect(find.text('Archive asset'), findsOneWidget);
      expect(find.text('Delete asset'), findsOneWidget);

      await tester.tap(find.text('Archive asset'));
      await tester.pumpAndSettle();
      expect(f.service.assets.single.archived, isTrue);
      expect(find.text('Archived assets'), findsOneWidget);

      final archivedMenu = find.byKey(ValueKey('asset-menu-${asset.id}'));
      await tester.ensureVisible(archivedMenu);
      await tester.pumpAndSettle();
      await tester.tap(archivedMenu);
      await tester.pumpAndSettle();
      expect(find.text('Restore asset'), findsOneWidget);
      expect(find.text('Archive asset'), findsNothing);
    });
  });

  testWidgets('the trend states how much record it is built on', (
    WidgetTester tester,
  ) async {
    final f = FinanceTestFixture.create();
    addTearDown(f.dispose);
    await f.settings.setDemoData(false);
    await f.seedAccount(id: 'a1', openingMinorUnits: 1000000);
    // A reading before the first load, so the service sees two of them.
    await f.repository.saveNetWorthSnapshot(
      NetWorthSnapshot(
        dayKey: '2026-12-05',
        capturedAt: DateTime(2026, 12, 5),
        netWorth: const Money(900000, Currency.egp),
        totalAssets: const Money(900000, Currency.egp),
        totalLiabilities: const Money(0, Currency.egp),
        totalCommitments: const Money(0, Currency.egp),
      ),
    );
    await f.service.initialize();

    await tester.pumpWidget(_app(f));
    await tester.pumpAndSettle();

    // The caption counts readings and days, so a week of data cannot be
    // mistaken for a month of it.
    final caption = find.byKey(const ValueKey('trend-caption'));
    expect(caption, findsOneWidget);
    expect(tester.widget<Text>(caption).data, contains('readings'));
    // The change names the day it is measured from.
    expect(find.byKey(const ValueKey('trend-change')), findsOneWidget);
  });
}
