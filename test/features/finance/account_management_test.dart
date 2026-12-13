import 'package:flutter_test/flutter_test.dart';
import 'package:qrsh/features/finance/domain/entities/account.dart';
import 'package:qrsh/features/finance/domain/entities/money.dart';
import 'package:qrsh/features/finance/finance_service.dart';

import 'support/finance_test_fixture.dart';

void main() {
  group('account management', () {
    late FinanceTestFixture f;

    setUp(() {
      f = FinanceTestFixture.create();
    });

    tearDown(() async {
      await f.dispose();
    });

    test(
      'updateAccount changes metadata but preserves opening balance',
      () async {
        await f.seedAccount(id: 'a1', name: 'Cash', openingMinorUnits: 10050);
        await f.service.initialize();

        final updated = await f.service.updateAccount(
          id: 'a1',
          name: 'Main wallet',
          type: AccountType.wallet,
        );

        expect(updated.name, 'Main wallet');
        expect(updated.type, AccountType.wallet);
        expect(updated.kind, AccountKind.asset);
        expect(updated.openingBalance, const Money(10050, Currency.egp));

        final persisted = await f.repository.findAccount('a1');
        expect(persisted!.name, 'Main wallet');
        expect(persisted.type, AccountType.wallet);
        expect(persisted.openingBalance.amount, 10050);
        expect(f.service.accounts.single.name, 'Main wallet');
      },
    );

    test('updateAccount keeps a liability account as a liability', () async {
      await f.seedAccount(
        id: 'a1',
        name: 'Loan',
        type: AccountType.liability,
        kind: AccountKind.liability,
      );
      await f.service.initialize();

      final updated = await f.service.updateAccount(
        id: 'a1',
        name: 'Car loan',
        type: AccountType.liability,
      );

      expect(updated.kind, AccountKind.liability);
      expect(updated.name, 'Car loan');
    });

    test('updateAccount preserves a custom liability kind', () async {
      await f.seedAccount(
        id: 'a1',
        name: 'Store debt',
        type: AccountType.custom,
        kind: AccountKind.liability,
        openingMinorUnits: 50000,
      );
      await f.service.initialize();
      expect(f.service.summary.netWorth.amount, -50000);

      final renamed = await f.service.updateAccount(
        id: 'a1',
        name: 'Supplier debt',
        type: AccountType.custom,
      );
      expect(renamed.kind, AccountKind.liability);
      expect(renamed.type, AccountType.custom);

      final retyped = await f.service.updateAccount(
        id: 'a1',
        name: 'Supplier debt',
        type: AccountType.wallet,
      );
      expect(retyped.type, AccountType.wallet);
      expect(retyped.kind, AccountKind.liability);

      final persisted = await f.repository.findAccount('a1');
      expect(persisted!.kind, AccountKind.liability);
      expect(persisted.type, AccountType.wallet);
      // A custom liability must keep reducing net worth after editing.
      expect(f.service.summary.netWorth.amount, -50000);
    });

    test('archived accounts are filtered from lists and totals', () async {
      await f.seedAccount(id: 'asset', openingMinorUnits: 10000);
      await f.seedAccount(
        id: 'debt',
        name: 'Loan',
        type: AccountType.liability,
        kind: AccountKind.liability,
        openingMinorUnits: 4000,
      );
      await f.service.initialize();

      expect(f.service.activeAccounts.map((a) => a.id), ['asset', 'debt']);
      expect(f.service.summary.totalAssets.amount, 10000);
      expect(f.service.summary.totalLiabilities.amount, 4000);
      expect(f.service.summary.netWorth.amount, 6000);

      await f.service.archiveAccount('asset', archived: true);
      await f.service.archiveAccount('debt', archived: true);

      expect(f.service.activeAccounts, isEmpty);
      expect(f.service.summary.totalAssets.amount, 0);
      expect(f.service.summary.totalLiabilities.amount, 0);
      expect(f.service.summary.netWorth.amount, 0);
    });

    test('updateAccount rejects an empty name', () async {
      await f.seedAccount(id: 'a1');
      await f.service.initialize();

      await expectLater(
        f.service.updateAccount(id: 'a1', name: '   ', type: AccountType.cash),
        throwsArgumentError,
      );
      final persisted = await f.repository.findAccount('a1');
      expect(persisted!.name, 'Cash');
    });

    test('archive hides an account from active lists and totals', () async {
      await f.seedAccount(id: 'a1', openingMinorUnits: 10000);
      await f.seedAccount(
        id: 'a2',
        name: 'Bank',
        type: AccountType.bank,
        openingMinorUnits: 5000,
      );
      await f.service.initialize();

      expect(f.service.activeAccounts.length, 2);
      expect(f.service.summary.totalAssets.amount, 15000);

      await f.service.archiveAccount('a1', archived: true);

      expect(f.service.activeAccounts.map((a) => a.id), isNot(contains('a1')));
      expect(
        f.service.accounts.firstWhere((a) => a.id == 'a1').archived,
        isTrue,
      );
      expect(f.service.summary.totalAssets.amount, 5000);

      await f.service.archiveAccount('a1', archived: false);
      expect(f.service.activeAccounts.length, 2);
      expect(f.service.summary.totalAssets.amount, 15000);
    });

    test('permanent delete is blocked by a primary transaction', () async {
      await f.seedAccount(id: 'a1');
      await f.service.initialize();
      await f.service.addIncome(
        accountId: 'a1',
        categoryId: 'cat-income',
        amountMinorUnits: 1000,
      );

      expect(f.service.transactionCountForAccount('a1'), 1);
      final result = await f.service.deleteAccount('a1');

      expect(result, AccountDeletionResult.blockedByHistory);
      expect(await f.repository.findAccount('a1'), isNotNull);
      expect(f.service.transactions, hasLength(1));

      await expectLater(
        f.repository.deleteAccount('a1'),
        throwsA(isA<StateError>()),
      );
      expect(await f.repository.findAccount('a1'), isNotNull);
    });

    test('permanent delete is blocked by a counterpart reference', () async {
      await f.seedAccount(id: 'a1');
      await f.seedAccount(id: 'a2', name: 'Bank', type: AccountType.bank);
      await f.service.initialize();
      await f.service.addTransfer(
        fromAccountId: 'a1',
        toAccountId: 'a2',
        amountMinorUnits: 2000,
      );

      expect(f.service.transactionCountForAccount('a2'), greaterThan(0));
      final result = await f.service.deleteAccount('a2');

      expect(result, AccountDeletionResult.blockedByHistory);
      expect(await f.repository.findAccount('a2'), isNotNull);
      expect(f.service.transactions, hasLength(2));
    });

    test('repository deleteAccount refuses and preserves history', () async {
      await f.seedAccount(id: 'a1');
      await f.seedAccount(id: 'a2', name: 'Bank', type: AccountType.bank);
      await f.service.initialize();
      await f.service.addTransfer(
        fromAccountId: 'a1',
        toAccountId: 'a2',
        amountMinorUnits: 2000,
      );

      await expectLater(
        f.repository.deleteAccount('a1'),
        throwsA(isA<StateError>()),
      );

      expect(await f.repository.findAccount('a1'), isNotNull);
      expect(await f.repository.findAccount('a2'), isNotNull);
      expect(await f.repository.getTransactions(), hasLength(2));
    });

    test('permanent delete succeeds when no history exists', () async {
      await f.seedAccount(id: 'a1');
      await f.service.initialize();

      final result = await f.service.deleteAccount('a1');

      expect(result, AccountDeletionResult.deleted);
      expect(await f.repository.findAccount('a1'), isNull);
      expect(f.service.accounts, isEmpty);
    });

    test('deleteAccount reports a missing account', () async {
      await f.service.initialize();

      expect(
        await f.service.deleteAccount('missing'),
        AccountDeletionResult.notFound,
      );
    });
  });
}
