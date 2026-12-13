import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qrsh/core/settings/app_settings_controller.dart';
import 'package:qrsh/core/settings/settings_storage.dart';
import 'package:qrsh/features/finance/data/persistence/app_database.drift.dart';
import 'package:qrsh/features/finance/domain/entities/account.dart';
import 'package:qrsh/features/finance/domain/entities/asset.dart';
import 'package:qrsh/features/finance/domain/entities/money.dart';
import 'package:qrsh/features/finance/finance_service.dart';
import 'package:qrsh/features/gamification/domain/gamification.dart';

import '../finance/support/finance_test_fixture.dart';

void main() {
  group('XP and levels', () {
    late FinanceTestFixture f;

    setUp(() {
      f = FinanceTestFixture.create();
    });

    tearDown(() async {
      await f.dispose();
    });

    test(
      'awards each first-time event exactly once with configured XP',
      () async {
        await f.service.initialize();
        expect(f.service.totalXp, 0);
        expect(f.service.levelProgress.level, 1);

        await f.service.createAccount(name: 'Cash', type: AccountType.cash);
        expect(f.service.totalXp, XpRules.firstAccount);
        expect(f.service.isAchievementUnlocked('account_opened'), isTrue);

        // A second account must not award again.
        await f.service.createAccount(name: 'Bank', type: AccountType.bank);
        expect(f.service.totalXp, XpRules.firstAccount);

        await f.service.addIncome(
          accountId: f.service.accounts.first.id,
          categoryId: 'cat-income',
          amountMinorUnits: 10000,
        );
        expect(f.service.totalXp, XpRules.firstAccount + XpRules.firstIncome);

        // A second income must not award again.
        await f.service.addIncome(
          accountId: f.service.accounts.first.id,
          categoryId: 'cat-income',
          amountMinorUnits: 5000,
        );
        expect(f.service.totalXp, XpRules.firstAccount + XpRules.firstIncome);

        await f.service.addExpense(
          accountId: f.service.accounts.first.id,
          categoryId: 'cat-expense',
          amountMinorUnits: 2000,
        );
        await f.service.addTransfer(
          fromAccountId: f.service.accounts[0].id,
          toAccountId: f.service.accounts[1].id,
          amountMinorUnits: 1000,
        );
        await f.service.createAccount(
          name: 'Loan',
          type: AccountType.liability,
          kind: AccountKind.liability,
        );
        final loan = f.service.accounts.last;
        await f.service.addBorrowing(
          assetAccountId: f.service.accounts[0].id,
          liabilityAccountId: loan.id,
          amountMinorUnits: 4000,
        );
        await f.service.addRepayment(
          assetAccountId: f.service.accounts[0].id,
          liabilityAccountId: loan.id,
          amountMinorUnits: 1000,
        );
        final asset = await f.service.createAsset(
          name: 'Gold',
          type: AssetType.gold,
          quantityScaled: 100000,
          unit: 'gram',
          purchaseCost: const Money(50000, Currency.egp),
          purchaseDate: DateTime(2026, 1, 1),
        );
        await f.service.recordValuation(
          assetId: asset.id,
          value: const Money(55000, Currency.egp),
          valuedAt: DateTime(2026, 2, 1),
        );

        const expected =
            XpRules.firstAccount +
            XpRules.firstIncome +
            XpRules.firstExpense +
            XpRules.firstTransfer +
            XpRules.firstBorrowing +
            XpRules.firstRepayment +
            XpRules.firstAsset +
            XpRules.firstAssetValuation;
        expect(f.service.totalXp, expected);
        expect(f.service.xpEvents, hasLength(8));
        expect(f.service.achievementUnlocks, hasLength(8));
        for (final definition in AchievementCatalog.all) {
          expect(
            f.service.isAchievementUnlocked(definition.id),
            isTrue,
            reason: definition.id,
          );
        }
      },
    );

    test('level thresholds are derived from total XP', () {
      expect(LevelSystem.progressFor(0).level, 1);
      expect(LevelSystem.progressFor(99).level, 1);
      expect(LevelSystem.progressFor(100).level, 2);
      expect(LevelSystem.progressFor(249).level, 2);
      expect(LevelSystem.progressFor(250).level, 3);
      expect(LevelSystem.progressFor(450).level, 4);
      expect(LevelSystem.progressFor(700).level, 5);

      final level2 = LevelSystem.progressFor(120);
      expect(level2.xpIntoLevel, 20);
      expect(level2.xpForNextLevel, 150);
      expect(level2.xpRemaining, 130);
      expect(level2.progress, closeTo(20 / 150, 0.0001));

      final max = LevelSystem.progressFor(900);
      expect(max.level, 5);
      expect(max.isMaxLevel, isTrue);
      expect(max.progress, 1);
    });

    test('awarded XP and unlocks survive a restart', () async {
      // The group fixture is unused here; close it before opening the
      // file-backed database so only one AppDatabase is ever open at a time.
      await f.dispose();

      final dir = await Directory.systemTemp.createTemp('qrsh_xp_test');
      final file = File('${dir.path}/xp.db');
      addTearDown(() async {
        if (dir.existsSync()) await dir.delete(recursive: true);
      });

      final settings = AppSettingsController(
        storage: InMemorySettingsStorage(),
      );
      final service = FinanceService(
        database: AppDatabase(NativeDatabase(file)),
        settings: settings,
      );
      await service.initialize();
      await service.createAccount(name: 'Cash', type: AccountType.cash);
      await service.addIncome(
        accountId: service.accounts.single.id,
        categoryId: 'cat-income',
        amountMinorUnits: 10000,
      );
      expect(service.totalXp, XpRules.firstAccount + XpRules.firstIncome);
      await service.close();
      settings.dispose();

      final settings2 = AppSettingsController(
        storage: InMemorySettingsStorage(),
      );
      final service2 = FinanceService(
        database: AppDatabase(NativeDatabase(file)),
        settings: settings2,
      );
      await service2.initialize();
      expect(service2.totalXp, XpRules.firstAccount + XpRules.firstIncome);
      expect(service2.isAchievementUnlocked('account_opened'), isTrue);
      expect(service2.isAchievementUnlocked('income_started'), isTrue);

      // The same events cannot be awarded again after a restart.
      await service2.createAccount(name: 'Bank', type: AccountType.bank);
      expect(service2.totalXp, XpRules.firstAccount + XpRules.firstIncome);
      await service2.close();
      settings2.dispose();
    });
  });
}
