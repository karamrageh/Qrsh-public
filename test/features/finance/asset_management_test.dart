import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qrsh/core/localization/app_finance_format.dart';
import 'package:qrsh/core/persistence/app_database.dart';
import 'package:qrsh/features/finance/data/repositories/drift_asset_repository.dart';
import 'package:qrsh/features/finance/domain/entities/asset.dart';
import 'package:qrsh/features/finance/domain/entities/asset_contribution.dart';
import 'package:qrsh/features/finance/domain/entities/money.dart';
import 'package:sqlite3/sqlite3.dart';

import 'support/finance_test_fixture.dart';

void main() {
  group('asset management', () {
    late FinanceTestFixture f;

    setUp(() {
      f = FinanceTestFixture.create();
    });

    tearDown(() async {
      await f.dispose();
    });

    test('createAsset preserves purchase cost and falls back to it', () async {
      await f.service.initialize();

      final asset = await f.service.createAsset(
        name: 'Gold bar',
        type: AssetType.gold,
        quantityScaled: 500000, // 50.0000 grams
        unit: 'gram',
        purchaseCost: const Money(12000000, Currency.egp),
        purchaseDate: DateTime(2026, 3, 1, 15, 30),
        notes: '  safe  ',
      );

      expect(asset.name, 'Gold bar');
      expect(asset.quantityScaled, 500000);
      expect(asset.unit, 'gram');
      expect(asset.purchaseCost, const Money(12000000, Currency.egp));
      expect(asset.purchaseDate, DateTime(2026, 3, 1));
      expect(asset.notes, 'safe');
      expect(f.service.activeAssets, hasLength(1));
      expect(
        f.service.currentValueOf(asset),
        const Money(12000000, Currency.egp),
      );
      expect(f.service.valuationsForAsset(asset.id), isEmpty);
    });

    test(
      'latest valuation drives current value and history is preserved',
      () async {
        await f.service.initialize();
        final asset = await f.service.createAsset(
          name: 'Flat',
          type: AssetType.property,
          quantityScaled: 1 << Asset.quantityDecimalDigits,
          unit: 'unit',
          purchaseCost: const Money(50000000, Currency.egp),
          purchaseDate: DateTime(2025, 1, 10),
        );

        await f.service.recordValuation(
          assetId: asset.id,
          value: const Money(55000000, Currency.egp),
          valuedAt: DateTime(2026, 1, 1),
        );
        await f.service.recordValuation(
          assetId: asset.id,
          value: const Money(60000000, Currency.egp),
          valuedAt: DateTime(2026, 6, 1),
        );

        expect(f.service.valuationsForAsset(asset.id), hasLength(2));
        expect(
          f.service.currentValueOf(asset),
          const Money(60000000, Currency.egp),
        );
        // Purchase cost itself is never mutated by a valuation.
        expect(asset.purchaseCost, const Money(50000000, Currency.egp));
        expect(asset.purchaseDate, DateTime(2025, 1, 10));
      },
    );

    test(
      'same-day valuation updates that day instead of duplicating',
      () async {
        await f.service.initialize();
        final asset = await f.service.createAsset(
          name: 'Car',
          type: AssetType.vehicle,
          quantityScaled: 1 << Asset.quantityDecimalDigits,
          unit: 'unit',
          purchaseCost: const Money(20000000, Currency.egp),
          purchaseDate: DateTime(2024, 6, 1),
        );

        final first = await f.service.recordValuation(
          assetId: asset.id,
          value: const Money(18000000, Currency.egp),
          valuedAt: DateTime(2026, 2, 1, 8),
        );
        final second = await f.service.recordValuation(
          assetId: asset.id,
          value: const Money(17000000, Currency.egp),
          valuedAt: DateTime(2026, 2, 1, 20),
        );

        expect(second.id, first.id);
        expect(f.service.valuationsForAsset(asset.id), hasLength(1));
        expect(
          f.service.currentValueOf(asset),
          const Money(17000000, Currency.egp),
        );
      },
    );

    test(
      'net worth includes active assets and excludes archived ones',
      () async {
        await f.seedAccount(id: 'a1', openingMinorUnits: 100000);
        await f.service.initialize();
        final gold = await f.service.createAsset(
          name: 'Gold',
          type: AssetType.gold,
          quantityScaled: 100000,
          unit: 'gram',
          purchaseCost: const Money(50000, Currency.egp),
          purchaseDate: DateTime(2026, 1, 1),
        );
        final car = await f.service.createAsset(
          name: 'Car',
          type: AssetType.vehicle,
          quantityScaled: 1 << Asset.quantityDecimalDigits,
          unit: 'unit',
          purchaseCost: const Money(70000, Currency.egp),
          purchaseDate: DateTime(2026, 1, 1),
        );
        await f.service.recordValuation(
          assetId: gold.id,
          value: const Money(60000, Currency.egp),
          valuedAt: DateTime(2026, 2, 1),
        );

        expect(
          f.service.summary.totalAssets,
          const Money(230000, Currency.egp),
        );
        expect(f.service.summary.netWorth, const Money(230000, Currency.egp));

        await f.service.archiveAsset(car.id, archived: true);
        expect(f.service.activeAssets, hasLength(1));
        expect(
          f.service.summary.totalAssets,
          const Money(160000, Currency.egp),
        );

        await f.service.archiveAsset(car.id, archived: false);
        expect(
          f.service.summary.totalAssets,
          const Money(230000, Currency.egp),
        );
      },
    );

    test(
      'updateAsset keeps purchase cost and purchase date immutable',
      () async {
        await f.service.initialize();
        final asset = await f.service.createAsset(
          name: 'Gold',
          type: AssetType.gold,
          quantityScaled: 100000,
          unit: 'gram',
          purchaseCost: const Money(50000, Currency.egp),
          purchaseDate: DateTime(2026, 1, 1),
        );

        final updated = await f.service.updateAsset(
          id: asset.id,
          name: 'Gold coins',
          type: AssetType.gold,
          quantityScaled: 200000,
          unit: 'gram',
          notes: 'inherited',
        );

        expect(updated.id, asset.id);
        expect(updated.name, 'Gold coins');
        expect(updated.quantityScaled, 200000);
        expect(updated.purchaseCost, asset.purchaseCost);
        expect(updated.purchaseDate, asset.purchaseDate);
        expect(f.service.activeAssets.single.name, 'Gold coins');
      },
    );

    test('asset validation rejects invalid input', () async {
      await f.service.initialize();

      await expectLater(
        f.service.createAsset(
          name: '   ',
          type: AssetType.other,
          quantityScaled: 10000,
          unit: 'piece',
          purchaseCost: const Money(100, Currency.egp),
          purchaseDate: DateTime(2026, 1, 1),
        ),
        throwsArgumentError,
      );
      await expectLater(
        f.service.createAsset(
          name: 'Item',
          type: AssetType.other,
          quantityScaled: 0,
          unit: 'piece',
          purchaseCost: const Money(100, Currency.egp),
          purchaseDate: DateTime(2026, 1, 1),
        ),
        throwsArgumentError,
      );
      await expectLater(
        f.service.createAsset(
          name: 'Item',
          type: AssetType.other,
          quantityScaled: 10000,
          unit: ' ',
          purchaseCost: const Money(100, Currency.egp),
          purchaseDate: DateTime(2026, 1, 1),
        ),
        throwsArgumentError,
      );
      await expectLater(
        f.service.createAsset(
          name: 'Item',
          type: AssetType.other,
          quantityScaled: 10000,
          unit: 'piece',
          purchaseCost: const Money(-1, Currency.egp),
          purchaseDate: DateTime(2026, 1, 1),
        ),
        throwsArgumentError,
      );
      expect(f.service.assets, isEmpty);
    });

    test('valuation currency must match the asset currency', () async {
      await f.service.initialize();
      final asset = await f.service.createAsset(
        name: 'Gold',
        type: AssetType.gold,
        quantityScaled: 100000,
        unit: 'gram',
        purchaseCost: const Money(50000, Currency.egp),
        purchaseDate: DateTime(2026, 1, 1),
      );

      await expectLater(
        f.service.recordValuation(
          assetId: asset.id,
          value: Money(50000, Currency.fromCode('USD')),
          valuedAt: DateTime(2026, 2, 1),
        ),
        throwsArgumentError,
      );
      expect(f.service.valuationsForAsset(asset.id), isEmpty);
    });

    test('deleteAsset removes only the asset and its valuations', () async {
      await f.seedAccount(id: 'a1', openingMinorUnits: 100000);
      await f.service.initialize();
      await f.service.addIncome(
        accountId: 'a1',
        categoryId: 'cat-income',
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

      expect(f.service.summary.netWorth, const Money(156000, Currency.egp));

      await f.service.deleteAsset(asset.id);

      expect(f.service.assets, isEmpty);
      expect(f.service.valuations, isEmpty);
      expect(f.service.accounts, hasLength(1));
      expect(f.service.transactions, hasLength(1));
      // Deleting the asset removes its holdings from net worth while keeping
      // the financial account balance and income history intact.
      expect(f.service.summary.netWorth, const Money(101000, Currency.egp));
    });

    test('quantity parsing accepts Arabic-Indic digits', () {
      expect(
        AppFinanceFormat.parseScaled('١٢٥٫٥٠٠٠', decimalDigits: 4),
        1255000,
      );
      expect(AppFinanceFormat.parseScaled('۵۰', decimalDigits: 4), 500000);
      expect(AppFinanceFormat.parseScaled('٠٫٥', decimalDigits: 4), 5000);
      expect(AppFinanceFormat.parseMinorUnits('١٬٢٥٠٫٢٥'), 125025);

      expect(
        AppFinanceFormat.scaled(
          -15000,
          decimalDigits: 4,
          locale: const Locale('en'),
        ),
        '-1.5',
      );
      expect(
        AppFinanceFormat.scaled(
          -15000,
          decimalDigits: 4,
          locale: const Locale('en'),
        ),
        isNot('-2.5'),
      );
    });

    test('quantity parsing accepts up to four decimals only', () {
      expect(AppFinanceFormat.parseScaled('50', decimalDigits: 4), 500000);
      expect(AppFinanceFormat.parseScaled('0.125', decimalDigits: 4), 1250);
      expect(AppFinanceFormat.parseScaled('1.00001', decimalDigits: 4), isNull);
      expect(AppFinanceFormat.parseScaled('-2', decimalDigits: 4), isNull);
    });
  });

  group('schema v1 to v2 migration', () {
    late Directory dir;

    setUp(() async {
      dir = await Directory.systemTemp.createTemp('qrsh_migration_test');
    });

    tearDown(() async {
      if (dir.existsSync()) await dir.delete(recursive: true);
    });

    test('preserves v1 rows and adds usable v2 tables', () async {
      final file = File('${dir.path}/v1.db');
      final sqlite = sqlite3.open(file.path);
      sqlite.execute('''
        CREATE TABLE accounts_table (
          id TEXT NOT NULL PRIMARY KEY,
          name TEXT NOT NULL,
          type TEXT NOT NULL,
          kind TEXT NOT NULL,
          currency TEXT NOT NULL,
          opening_minor_units INTEGER NOT NULL,
          archived INTEGER NOT NULL,
          created_at INTEGER NOT NULL,
          updated_at INTEGER NOT NULL
        );
      ''');
      sqlite.execute('''
        CREATE TABLE categories_table (
          id TEXT NOT NULL PRIMARY KEY,
          name TEXT NOT NULL,
          type TEXT NOT NULL,
          icon TEXT NOT NULL,
          created_at INTEGER NOT NULL
        );
      ''');
      sqlite.execute('''
        CREATE TABLE transactions_table (
          id TEXT NOT NULL PRIMARY KEY,
          type TEXT NOT NULL,
          signed_amount INTEGER NOT NULL,
          currency TEXT NOT NULL,
          date INTEGER NOT NULL,
          account_id TEXT NOT NULL,
          counterpart_account_id TEXT NULL,
          category_id TEXT NULL,
          notes TEXT NULL,
          "group" TEXT NULL,
          idempotency_key TEXT NULL UNIQUE,
          created_at INTEGER NOT NULL,
          updated_at INTEGER NOT NULL
        );
      ''');
      sqlite.execute(
        "INSERT INTO accounts_table VALUES "
        "('acc-1', 'Cash', 'cash', 'asset', 'EGP', 100000, 0, 1000, 1000)",
      );
      sqlite.execute(
        "INSERT INTO categories_table VALUES "
        "('cat-1', 'Salary', 'income', 'wallet', 1000)",
      );
      sqlite.execute(
        "INSERT INTO transactions_table VALUES "
        "('tx-1', 'income', 25000, 'EGP', 2000, 'acc-1', NULL, 'cat-1', "
        "'Opening', NULL, 'v1:tx-1', 2000, 2000)",
      );
      sqlite.execute('PRAGMA user_version = 1');
      sqlite.close();

      final db = AppDatabase(NativeDatabase(file));
      addTearDown(db.close);

      expect(db.schemaVersion, 5);
      // The v3 snapshot table is created by the same upgrade, and a v1
      // database starts with no history rather than with an invented one.
      expect(await db.select(db.netWorthSnapshotsTable).get(), isEmpty);
      final accounts = await db.select(db.accountsTable).get();
      expect(accounts, hasLength(1));
      expect(accounts.single.id, 'acc-1');
      expect(accounts.single.openingMinorUnits, 100000);

      final categories = await db.select(db.categoriesTable).get();
      expect(categories, hasLength(1));
      final transactions = await db.select(db.transactionsTable).get();
      expect(transactions, hasLength(1));
      expect(transactions.single.signedAmount, 25000);
      expect(transactions.single.idempotencyKey, 'v1:tx-1');

      // New v2 tables must be usable on the migrated file.
      final assets = DriftAssetRepository(db);
      await assets.saveAsset(
        Asset(
          id: 'asset-1',
          name: 'Gold',
          type: AssetType.gold,
          quantityScaled: 100000,
          unit: 'gram',
          purchaseCost: const Money(50000, Currency.egp),
          purchaseDate: DateTime(2026, 1, 1),
          createdAt: DateTime(2026, 1, 1),
        ),
      );
      expect(await assets.getAssets(), hasLength(1));

      // The v4 contributions table is created by the same upgrade and is
      // usable on the migrated file.
      final contributions = DriftAssetRepository(db);
      await contributions.saveContribution(
        AssetContribution(
          id: 'contrib-1',
          assetId: 'asset-1',
          amount: const Money(50000, Currency.egp),
          contributedAt: DateTime(2026, 1, 1),
          createdAt: DateTime(2026, 1, 1),
        ),
      );
      expect(await contributions.getContributions(), hasLength(1));

      final version = await db.customSelect('PRAGMA user_version').getSingle();
      expect(version.data.values.single, 5);
    });
  });
}
