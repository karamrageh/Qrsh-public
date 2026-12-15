import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qrsh/core/persistence/app_database.dart';
import 'package:qrsh/core/settings/app_settings_controller.dart';
import 'package:qrsh/core/settings/settings_storage.dart';
import 'package:qrsh/features/backup/domain/backup_envelope.dart';
import 'package:qrsh/features/backup/domain/database_file.dart';
import 'package:qrsh/features/finance/domain/entities/account.dart';
import 'package:qrsh/features/finance/domain/entities/asset.dart';
import 'package:qrsh/features/finance/domain/entities/money.dart';
import 'package:qrsh/features/finance/finance_service.dart';

const _passphrase = 'a passphrase only he knows';
const _recovery = 'ABCD-EFGH-JKMN-PQRS-TUVW-XYZ2-3456-7890';

String _temp(String name) => '${Directory.systemTemp.path}/qrsh_$name';

AppSettingsController _settings() => AppSettingsController(
  storage: InMemorySettingsStorage({
    AppSettingsController.onboardingKey: 'true',
    AppSettingsController.demoKey: 'false',
  }),
);

Future<FinanceService> _open(String path) async {
  final settings = _settings();
  await settings.load();
  final service = FinanceService(
    database: AppDatabase(NativeDatabase(File(path))),
    settings: settings,
  );
  await service.initialize();
  return service;
}

void main() {
  setUp(() {
    for (final name in ['live.db', 'newphone.db', 'live.db.restoring']) {
      final file = File(_temp(name));
      if (file.existsSync()) file.deleteSync();
    }
  });

  test(
    'write, back up, wipe, restore, and the figures are identical',
    () async {
      // The phone he is using now.
      final live = await _open(_temp('live.db'));
      final account = await live.createAccount(
        name: 'Cash',
        type: AccountType.cash,
        openingBalance: const Money(9000000, Currency.egp),
      );
      await live.addExpense(
        accountId: account.id,
        categoryId: 'cat-expense',
        amountMinorUnits: 125050,
      );
      await live.addIncome(
        accountId: account.id,
        categoryId: 'cat-income',
        amountMinorUnits: 500000,
      );
      await live.createAsset(
        name: 'Gold',
        type: AssetType.gold,
        quantityScaled: 1000,
        unit: 'gram',
        purchaseCost: const Money(4500000, Currency.egp),
        purchaseDate: DateTime(2026, 11, 1),
      );

      final netWorth = live.summary.netWorth.amount;
      final assets = live.summary.totalAssets.amount;
      final accountCount = live.accounts.length;
      final transactionCount = live.transactions.length;
      final snapshotCount = live.netWorthSnapshots.length;
      expect(netWorth, isNot(0));
      expect(transactionCount, 2);

      // The backup, encrypted, as it would leave the device.
      final databaseBytes = await DatabaseFile.snapshot(
        live.database!,
        scratchPath: _temp('scratch.db'),
      );
      final file = await BackupEnvelope.seal(
        payload: databaseBytes,
        passphrase: _passphrase,
        recoveryCode: _recovery,
        rounds: 100000,
      );

      // The phone is gone. The app closes and the ledger file with it.
      await live.close();
      File(_temp('live.db')).deleteSync();

      // The new phone: a fresh install, then the backup file.
      final opened = await BackupEnvelope.openWithPassphrase(
        file: file,
        passphrase: _passphrase,
      );
      await DatabaseFile.write(
        Uint8List.fromList(opened),
        _temp('newphone.db'),
      );
      final restored = await _open(_temp('newphone.db'));

      expect(restored.summary.netWorth.amount, netWorth);
      expect(restored.summary.totalAssets.amount, assets);
      expect(restored.accounts.length, accountCount);
      expect(restored.transactions.length, transactionCount);
      expect(restored.netWorthSnapshots.length, snapshotCount);
      expect(restored.accounts.single.name, 'Cash');
      expect(
        restored.transactions.map((t) => t.signedAmount).toList()..sort(),
        live.transactions.map((t) => t.signedAmount).toList()..sort(),
      );
      await restored.close();
    },
  );

  test('the recovery code restores the same ledger', () async {
    final live = await _open(_temp('live.db'));
    final account = await live.createAccount(
      name: 'Wallet',
      type: AccountType.wallet,
      openingBalance: const Money(250000, Currency.egp),
    );
    await live.addExpense(
      accountId: account.id,
      categoryId: 'cat-expense',
      amountMinorUnits: 50000,
    );
    final netWorth = live.summary.netWorth.amount;

    final bytes = await DatabaseFile.snapshot(
      live.database!,
      scratchPath: _temp('scratch.db'),
    );
    final file = await BackupEnvelope.seal(
      payload: bytes,
      passphrase: _passphrase,
      recoveryCode: _recovery,
      rounds: 100000,
    );
    await live.close();
    File(_temp('live.db')).deleteSync();

    final opened = await BackupEnvelope.openWithRecoveryCode(
      file: file,
      recoveryCode: _recovery,
    );
    await DatabaseFile.write(Uint8List.fromList(opened), _temp('newphone.db'));
    final restored = await _open(_temp('newphone.db'));

    expect(restored.summary.netWorth.amount, netWorth);
    expect(restored.accounts.single.name, 'Wallet');
    await restored.close();
  });

  test('an empty ledger backs up and restores as an empty ledger', () async {
    final live = await _open(_temp('live.db'));
    final bytes = await DatabaseFile.snapshot(
      live.database!,
      scratchPath: _temp('scratch.db'),
    );
    final file = await BackupEnvelope.seal(
      payload: bytes,
      passphrase: _passphrase,
      recoveryCode: _recovery,
      rounds: 100000,
    );
    await live.close();
    File(_temp('live.db')).deleteSync();

    final opened = await BackupEnvelope.openWithPassphrase(
      file: file,
      passphrase: _passphrase,
    );
    await DatabaseFile.write(Uint8List.fromList(opened), _temp('newphone.db'));
    final restored = await _open(_temp('newphone.db'));

    expect(restored.accounts, isEmpty);
    expect(restored.transactions, isEmpty);
    await restored.close();
  });
}
