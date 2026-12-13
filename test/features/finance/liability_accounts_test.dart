import 'package:flutter_test/flutter_test.dart';
import 'package:qrsh/core/localization/app_strings.dart';
import 'package:qrsh/features/finance/domain/entities/account.dart';
import 'package:qrsh/features/finance/domain/entities/commitment.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    as flutter_localizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qrsh/core/localization/app_localizations.dart';
import 'package:qrsh/features/finance/domain/entities/money.dart';
import 'package:qrsh/features/money/presentation/money_page.dart';
import 'package:qrsh/features/wealth/presentation/wealth_page.dart';

import '../../support/providers.dart';

import 'support/finance_test_fixture.dart';

void main() {
  group('a credit account', () {
    test(
      'is created as a liability, whatever the caller forgot to say',
      () async {
        final f = FinanceTestFixture.create();
        addTearDown(f.dispose);
        await f.settings.setDemoData(false);

        final card = await f.service.createAccount(
          name: 'Visa',
          type: AccountType.liability,
        );

        expect(card.kind, AccountKind.liability);
      },
    );

    test('spending on it lowers net worth and never raises it', () async {
      final f = FinanceTestFixture.create();
      addTearDown(f.dispose);
      await f.settings.setDemoData(false);
      final cash = await f.service.createAccount(
        name: 'Cash',
        type: AccountType.cash,
      );
      await f.service.addIncome(
        accountId: cash.id,
        categoryId: 'cat-income',
        amountMinorUnits: 100000,
      );
      final card = await f.service.createAccount(
        name: 'Visa',
        type: AccountType.liability,
        creditLimit: const Money(500000, Currency.egp),
      );

      final before = f.service.summary;
      await f.service.addExpense(
        accountId: card.id,
        categoryId: 'cat-expense',
        amountMinorUnits: 30000,
      );
      final after = f.service.summary;

      // 1,000.00 owned, 300.00 owed: net worth 700.00. Before the fix this read
      // 1,300.00, because a negative liability balance was being subtracted.
      expect(before.netWorth, const Money(100000, Currency.egp));
      expect(after.netWorth, const Money(70000, Currency.egp));
      expect(after.totalLiabilities, const Money(30000, Currency.egp));
      expect(after.totalAssets, const Money(100000, Currency.egp));
    });

    test('leaves cash and what is available to spend untouched', () async {
      final f = FinanceTestFixture.create();
      addTearDown(f.dispose);
      await f.settings.setDemoData(false);
      final cash = await f.service.createAccount(
        name: 'Cash',
        type: AccountType.cash,
      );
      await f.service.addIncome(
        accountId: cash.id,
        categoryId: 'cat-income',
        amountMinorUnits: 100000,
      );
      final card = await f.service.createAccount(
        name: 'Visa',
        type: AccountType.liability,
      );

      await f.service.addExpense(
        accountId: card.id,
        categoryId: 'cat-expense',
        amountMinorUnits: 30000,
      );

      expect(
        f.service.accountBalances[cash.id],
        const Money(100000, Currency.egp),
      );
      expect(
        f.service.summary.availableLiquidFunds,
        const Money(100000, Currency.egp),
      );
      // Credit capacity never joins what is available to spend.
      expect(
        f.service.summary.availableAfterCommitments,
        const Money(100000, Currency.egp),
      );
    });

    test(
      'reports limit, used and available as three separate figures',
      () async {
        final f = FinanceTestFixture.create();
        addTearDown(f.dispose);
        await f.settings.setDemoData(false);
        final card = await f.service.createAccount(
          name: 'Visa',
          type: AccountType.liability,
          creditLimit: const Money(500000, Currency.egp),
        );
        await f.service.addExpense(
          accountId: card.id,
          categoryId: 'cat-expense',
          amountMinorUnits: 120000,
        );

        final summary = f.service.summary;
        expect(summary.hasCreditLimit, isTrue);
        expect(summary.creditLimit, const Money(500000, Currency.egp));
        expect(summary.creditUsed, const Money(120000, Currency.egp));
        expect(summary.creditAvailable, const Money(380000, Currency.egp));
        // The available credit is capacity, not money: it is in none of the
        // figures that answer "what do I have".
        expect(summary.totalAssets, const Money(0, Currency.egp));
        expect(summary.availableLiquidFunds, const Money(0, Currency.egp));
      },
    );

    test('an account without a limit does not invent one', () async {
      final f = FinanceTestFixture.create();
      addTearDown(f.dispose);
      await f.settings.setDemoData(false);
      await f.service.createAccount(name: 'Cash', type: AccountType.cash);

      expect(f.service.summary.hasCreditLimit, isFalse);
      expect(f.service.summary.creditAvailable, const Money(0, Currency.egp));
    });
  });

  testWidgets('the card row names the limit as borrowing capacity', (
    tester,
  ) async {
    final f = FinanceTestFixture.create();
    addTearDown(f.dispose);
    await f.settings.setDemoData(false);
    final card = await f.service.createAccount(
      name: 'Visa',
      type: AccountType.liability,
      creditLimit: const Money(500000, Currency.egp),
    );
    await f.service.addExpense(
      accountId: card.id,
      categoryId: 'cat-expense',
      amountMinorUnits: 120000,
    );

    await tester.pumpWidget(
      withProviders(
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
      ),
    );
    await tester.pumpAndSettle();

    final s = const AppStrings(Locale('en'));
    // Used, limit and available, with the available figure labelled as credit
    // and not sitting there as if it were money.
    expect(
      find.byKey(ValueKey('account-used-label-${card.id}')),
      findsOneWidget,
    );
    expect(find.textContaining(s.creditAvailable), findsWidgets);
    expect(find.textContaining(s.creditLimit), findsWidgets);
  });

  testWidgets('Wealth separates owed, coming and available credit', (
    tester,
  ) async {
    final f = FinanceTestFixture.create();
    addTearDown(f.dispose);
    await f.settings.setDemoData(false);
    final card = await f.service.createAccount(
      name: 'Visa',
      type: AccountType.liability,
      creditLimit: const Money(500000, Currency.egp),
    );
    await f.service.addExpense(
      accountId: card.id,
      categoryId: 'cat-expense',
      amountMinorUnits: 120000,
    );
    await f.service.addCommitment(
      label: 'Rent',
      amount: const Money(250000, Currency.egp),
      kind: CommitmentKind.housing,
      dueDate: DateTime.now(),
    );

    await tester.pumpWidget(
      withProviders(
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
      ),
    );
    await tester.pumpAndSettle();

    final s = const AppStrings(Locale('en'));
    expect(find.text(s.owedNow), findsWidgets);
    expect(find.text(s.commitmentsComing), findsOneWidget);
    expect(find.text(s.creditAvailable), findsOneWidget);
    // The line that stops a limit reading as money.
    expect(find.text(s.creditNotDebt), findsOneWidget);
  });
}
