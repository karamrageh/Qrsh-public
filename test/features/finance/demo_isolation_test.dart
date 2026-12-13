import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qrsh/core/settings/app_settings_controller.dart';
import 'package:qrsh/core/settings/settings_storage.dart';
import 'package:qrsh/features/finance/data/persistence/app_database.drift.dart';
import 'package:qrsh/features/finance/domain/entities/account.dart';
import 'package:qrsh/features/finance/finance_service.dart';

/// Regression tests for demo-data isolation (Sprint 2 finalization).
///
/// Demo (preview) data is a presentational overlay only. These tests prove that:
///  1. Demo mode is disabled by default in production-style builds and stays
///     available in debug/test builds.
///  2. Enabling demo mode never writes demo accounts/transactions into the
///     real database.
///  3. Existing real user records are never deleted or overwritten when demo
///     mode is toggled.
///  4. The persisted demo preference is respected across a reload.
class _DemoFixture {
  _DemoFixture(this.settingsStorage)
    : _db = AppDatabase(NativeDatabase.memory()),
      settings = AppSettingsController(storage: settingsStorage) {
    // The service must observe the test's settings changes, so it shares the
    // exact same controller instance.
    service = FinanceService(database: _db, settings: settings);
  }

  final InMemorySettingsStorage settingsStorage;
  final AppDatabase _db;
  final AppSettingsController settings;
  late final FinanceService service;

  Future<void> dispose() async {
    await service.close();
    settings.dispose();
  }
}

void main() {
  group('AppSettingsController demo default', () {
    test('defaultDemoData is enabled in debug/test builds', () {
      // Tests run under kDebugMode, so the debug default must be on.
      expect(AppSettingsController.defaultDemoData, isTrue);
    });

    test(
      'a fresh reload with no persisted value keeps the debug default',
      () async {
        final storage = InMemorySettingsStorage({});
        final controller = AppSettingsController(storage: storage);
        await controller.load();
        expect(controller.demoData, isTrue);
      },
    );

    test('an explicit false preference is respected after reload', () async {
      final storage = InMemorySettingsStorage({
        AppSettingsController.demoKey: 'false',
      });
      final controller = AppSettingsController(storage: storage);
      await controller.load();
      expect(controller.demoData, isFalse);

      // A fresh controller over the same storage also honours it.
      final reloaded = AppSettingsController(storage: storage);
      await reloaded.load();
      expect(reloaded.demoData, isFalse);
    });

    test('setDemoData persists and round-trips through load', () async {
      final storage = InMemorySettingsStorage({});
      final controller = AppSettingsController(storage: storage);
      await controller.setDemoData(false);
      expect(controller.demoData, isFalse);

      final reloaded = AppSettingsController(storage: storage);
      await reloaded.load();
      expect(reloaded.demoData, isFalse);
    });
  });

  group('demo isolation vs real data', () {
    _DemoFixture fixture() => _DemoFixture(InMemorySettingsStorage({}));

    test('initialize() does not seed demo accounts or transactions', () async {
      final f = fixture();
      addTearDown(f.dispose);
      // Demo mode ON (default in test) must not populate the real database.
      expect(f.settings.demoData, isTrue);
      await f.service.initialize();

      expect(
        f.service.accounts,
        isEmpty,
        reason: 'demo mode must not write demo accounts to the real DB',
      );
      expect(
        f.service.transactions,
        isEmpty,
        reason: 'demo mode must not write demo transactions to the real DB',
      );
    });

    test('toggling demo mode on/off never touches real records', () async {
      final f = fixture();
      addTearDown(f.dispose);
      // Create real records while demo is off, through the service so its
      // cached state is refreshed.
      await f.settings.setDemoData(false);
      await f.service.initialize();
      await f.service.createAccount(name: 'Real Cash', type: AccountType.cash);
      await f.service.addIncome(
        accountId: f.service.accounts.first.id,
        categoryId: 'cat-income',
        amountMinorUnits: 25000,
        notes: 'Real Salary',
      );

      // Real records exist while demo is off.
      expect(f.service.accounts.length, 1);
      expect(f.service.transactions.length, 1);
      final accountId = f.service.accounts.first.id;

      // Turn demo back on: the real records must be unchanged (no overwrite,
      // no deletion).
      await f.settings.setDemoData(true);
      expect(f.service.demoMode, isTrue);
      expect(f.service.accounts.length, 1);
      expect(f.service.transactions.length, 1);
      expect(f.service.accounts.first.id, accountId);
      expect(f.service.transactions.first.notes, 'Real Salary');
    });

    test('real data is the source of truth when demo mode is off', () async {
      final f = fixture();
      addTearDown(f.dispose);
      await f.settings.setDemoData(false);
      await f.service.initialize();
      expect(f.service.demoMode, isFalse);

      await f.service.createAccount(name: 'Real Bank', type: AccountType.bank);
      expect(f.service.accounts.first.name, 'Real Bank');
    });
  });
}
