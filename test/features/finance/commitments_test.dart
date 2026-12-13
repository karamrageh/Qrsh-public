import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    as flutter_localizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qrsh/core/localization/app_localizations.dart';
import 'package:qrsh/features/finance/domain/entities/commitment.dart';
import 'package:qrsh/features/finance/domain/entities/money.dart';
import 'package:qrsh/features/home/presentation/home_page.dart';
import 'package:qrsh/features/money/presentation/money_page.dart';

import '../../support/providers.dart';
import 'support/finance_test_fixture.dart';

Widget _app(FinanceTestFixture f, Widget page) {
  return withProviders(
    MaterialApp(
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        flutter_localizations.GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        AppLocalizations(),
      ],
      home: page,
    ),
    settings: f.settings,
    finance: f.service,
  );
}

void main() {
  testWidgets('a commitment is persisted and reduces what is available', (
    tester,
  ) async {
    final f = FinanceTestFixture.create();
    addTearDown(f.dispose);
    await f.settings.setDemoData(false);
    await f.seedAccount(id: 'a1', openingMinorUnits: 1000000);
    await f.service.initialize();

    expect(f.service.commitments, isEmpty);
    expect(
      f.service.summary.availableAfterCommitments,
      f.service.summary.availableLiquidFunds,
    );

    await f.service.addCommitment(
      label: 'Rent',
      amount: const Money(250000, Currency.egp),
      kind: CommitmentKind.housing,
      dueDate: DateTime.now(),
    );

    // It is stored, it is not a debt, and it is set aside from what is
    // available rather than from what the user owns.
    expect(f.service.commitments, hasLength(1));
    final stored = await f.repository.getCommitments();
    expect(stored.single.label, 'Rent');
    expect(stored.single.amount, const Money(250000, Currency.egp));
    expect(
      f.service.summary.totalCommitments,
      const Money(250000, Currency.egp),
    );
    expect(
      f.service.summary.availableAfterCommitments,
      f.service.summary.availableLiquidFunds -
          const Money(250000, Currency.egp),
    );
    expect(f.service.summary.netWorth, f.service.summary.totalAssets);
  });

  testWidgets('Money lists the commitments that exist', (tester) async {
    final f = FinanceTestFixture.create();
    addTearDown(f.dispose);
    await f.settings.setDemoData(false);
    await f.seedAccount(id: 'a1', openingMinorUnits: 1000000);
    await f.service.initialize();
    await f.service.addCommitment(
      label: 'Internet',
      amount: const Money(45000, Currency.egp),
      kind: CommitmentKind.utility,
      dueDate: DateTime.now(),
    );

    await tester.pumpWidget(_app(f, const MoneyPage()));
    await tester.pumpAndSettle();

    // The commitment is on the screen the person records it from, with its
    // amount, so the figure that leaves the balance is visible where it is set.
    expect(find.text('Internet'), findsOneWidget);
    expect(find.textContaining('450.00'), findsWidgets);
  });

  testWidgets('Money records a commitment through the dialog and shows it', (
    tester,
  ) async {
    final f = FinanceTestFixture.create();
    addTearDown(f.dispose);
    await f.settings.setDemoData(false);
    await f.seedAccount(id: 'a1', openingMinorUnits: 1000000);
    await f.service.initialize();

    await tester.pumpWidget(_app(f, const MoneyPage()));
    await tester.pumpAndSettle();

    final addButton = find.text('Add');
    await tester.ensureVisible(addButton.first);
    await tester.pumpAndSettle();
    await tester.tap(addButton.first);
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('commitment-label-field')),
      'Internet',
    );
    await tester.enterText(
      find.byKey(const ValueKey('commitment-amount-field')),
      '450',
    );
    await tester.tap(find.byKey(const ValueKey('commitment-save-button')));
    await tester.pumpAndSettle();

    // Recorded, and on the screen the moment the dialog closes: the closing
    // route must not take the fields with it, and the page must rebuild.
    expect(f.service.commitments.single.label, 'Internet');
    expect(
      f.service.commitments.single.amount,
      const Money(45000, Currency.egp),
    );
    expect(find.text('Internet'), findsOneWidget);
  });

  testWidgets('Home states what is available after commitments', (
    tester,
  ) async {
    final f = FinanceTestFixture.create();
    addTearDown(f.dispose);
    await f.settings.setDemoData(false);
    await f.seedAccount(id: 'a1', openingMinorUnits: 1000000);
    await f.service.initialize();
    await f.service.addCommitment(
      label: 'Rent',
      amount: const Money(250000, Currency.egp),
      kind: CommitmentKind.housing,
      dueDate: DateTime.now(),
    );

    await tester.pumpWidget(
      _app(f, const HomePage(onOpenProfile: _noop, onOpenSettings: _noop)),
    );
    await tester.pumpAndSettle();

    // Liquid funds are 10,000.00 and the commitment is 2,500.00, so the line
    // is 7,500.00 rather than the liquid figure wearing another label.
    expect(find.textContaining('7,500.00'), findsWidgets);
  });
}

void _noop() {}
