import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qrsh/core/persistence/app_database.dart';
import 'package:qrsh/core/settings/settings_storage.dart';
import 'package:qrsh/features/backup/domain/backup_envelope.dart';
import 'package:qrsh/features/backup/domain/backup_folder.dart';
import 'package:qrsh/features/backup/domain/backup_service.dart';
import 'package:qrsh/features/backup/domain/device_key.dart';
import 'package:qrsh/features/finance/domain/entities/account.dart';
import 'package:qrsh/features/finance/domain/entities/money.dart';
import 'package:qrsh/features/finance/finance_service.dart';
import 'package:qrsh/core/settings/app_settings_controller.dart';

/// A folder that lives in memory, so the service can be tested without a
/// storage-access grant.
class FakeFolder implements BackupFolder {
  FakeFolder({this.granted = true});

  final Map<String, Uint8List> files = {};
  bool granted;
  bool chooseGrants = true;
  bool throwOnWrite = false;

  @override
  Future<bool> isGranted() async => granted;

  @override
  Future<bool> choose() async {
    granted = chooseGrants;
    return granted;
  }

  @override
  Future<void> write(String name, Uint8List bytes) async {
    if (throwOnWrite) throw const BackupFolderUnavailable('revoked');
    files[name] = bytes;
  }

  @override
  Future<Uint8List?> read(String name) async => files[name];

  @override
  Future<List<String>> list() async => files.keys.toList();
}

/// A device key that can be invalidated on demand.
class FakeDeviceKey implements DeviceKey {
  FakeDeviceKey({this.available = true});

  bool available;
  bool gone = false;
  int resetCount = 0;

  @override
  Future<bool> isAvailable() async => available;

  @override
  Future<Uint8List> wrap(List<int> key) async {
    if (gone) throw const DeviceKeyGone('invalidated');
    return Uint8List.fromList(key.reversed.toList());
  }

  @override
  Future<Uint8List> unwrap(List<int> wrapped) async {
    if (gone) throw const DeviceKeyGone('invalidated');
    return Uint8List.fromList(wrapped.reversed.toList());
  }

  @override
  Future<void> reset() async {
    resetCount++;
    gone = false;
  }
}

void main() {
  late Directory scratch;
  late AppDatabase database;
  late FakeFolder folder;
  late FakeDeviceKey deviceKey;
  late InMemorySettingsStorage storage;
  late BackupService service;
  late FinanceService finance;

  setUp(() async {
    scratch = Directory.systemTemp.createTempSync('qrsh_backup_');
    final dbFile = File('${scratch.path}/live.db');
    database = AppDatabase(NativeDatabase(dbFile));
    final settings = AppSettingsController(storage: InMemorySettingsStorage());
    await settings.load();
    finance = FinanceService(database: database, settings: settings);
    await finance.initialize();
    final account = await finance.createAccount(
      name: 'Cash',
      type: AccountType.cash,
      openingBalance: const Money(100000, Currency.egp),
    );
    await finance.addIncome(
      accountId: account.id,
      categoryId: 'cat-income',
      amountMinorUnits: 50000,
    );

    folder = FakeFolder();
    deviceKey = FakeDeviceKey();
    storage = InMemorySettingsStorage();
    service = BackupService(
      database: database,
      folder: folder,
      deviceKey: deviceKey,
      storage: storage,
      scratchDirectory: scratch.path,
      databasePath: dbFile.path,
      clock: () => DateTime(2026, 12, 16, 10, 30),
    );
  });

  tearDown(() async {
    await finance.close();
    if (scratch.existsSync()) scratch.deleteSync(recursive: true);
  });

  test(
    'a backup is written, named by its time, and opens with either secret',
    () async {
      final status = await service.backupNow(
        passphrase: 'a passphrase',
        recoveryCode: 'ABCD-EFGH-JKMN-PQRS-TUVW-XYZ2-3456-7890',
      );

      expect(status.lastWrittenAt, DateTime(2026, 12, 16, 10, 30));
      expect(status.lastError, isNull);
      expect(folder.files.keys.single, 'qrsh-backup-20261216-1030.qrshbackup');

      final file = folder.files.values.single;
      expect(BackupEnvelope.availableSecrets(file), {
        BackupSecret.passphrase,
        BackupSecret.recoveryCode,
        BackupSecret.deviceKey,
      });
      expect(
        await BackupEnvelope.openWithPassphrase(
          file: file,
          passphrase: 'a passphrase',
        ),
        isNotEmpty,
      );
    },
  );

  test('no folder grant means no backup, and the reason is recorded', () async {
    folder.granted = false;

    final status = await service.backupNow(passphrase: 'p', recoveryCode: 'r');

    expect(status.lastError, 'no folder');
    expect(status.folderGranted, isFalse);
    expect(folder.files, isEmpty);
  });

  test('choosing a folder records the grant', () async {
    folder.granted = false;
    await service.load();

    expect(await service.chooseFolder(), isTrue);
    expect(service.status.folderGranted, isTrue);
  });

  test('a folder that disappears is reported, not swallowed', () async {
    folder.throwOnWrite = true;

    final status = await service.backupNow(passphrase: 'p', recoveryCode: 'r');

    expect(status.lastError, 'folder unavailable');
  });

  test(
    'an invalidated device key costs the automatic wrap, not the backup',
    () async {
      deviceKey.gone = true;

      final status = await service.backupNow(
        passphrase: 'p',
        recoveryCode: 'r',
      );

      expect(deviceKey.resetCount, 1);
      expect(status.lastError, isNull);
      expect(folder.files, isNotEmpty);
      // The file still opens with the secrets the user holds.
      final file = folder.files.values.single;
      expect(BackupEnvelope.availableSecrets(file), {
        BackupSecret.passphrase,
        BackupSecret.recoveryCode,
      });
    },
  );

  test(
    'a device with no keystore still writes a backup with his secrets',
    () async {
      deviceKey.available = false;

      final status = await service.backupNow(
        passphrase: 'p',
        recoveryCode: 'r',
      );

      expect(status.lastError, isNull);
      expect(BackupEnvelope.availableSecrets(folder.files.values.single), {
        BackupSecret.passphrase,
        BackupSecret.recoveryCode,
      });
    },
  );

  test('an automatic backup with no secret at all is refused', () async {
    deviceKey.available = false;

    final status = await service.backupAutomatically();

    expect(status.lastError, 'no secret');
    expect(folder.files, isEmpty);
  });

  test('a written backup can be read back by name and opened', () async {
    await service.backupNow(passphrase: 'p', recoveryCode: 'r');
    final name = (await service.listBackups()).single;

    final file = await service.readBackup(name);
    expect(file, isNotNull);

    final opened = await service.openBackup(
      file: file!,
      secret: 'p',
      kind: BackupSecret.passphrase,
    );
    expect(opened, isNotEmpty);
  });

  test('a name that is not there reads as null', () async {
    expect(await service.readBackup('qrsh-backup-missing.qrshbackup'), isNull);
  });

  test('a device key is never offered as something to type', () async {
    await service.backupNow(passphrase: 'p', recoveryCode: 'r');
    final file = await service.readBackup((await service.listBackups()).single);

    expect(
      () => service.openBackup(
        file: file!,
        secret: 'anything',
        kind: BackupSecret.deviceKey,
      ),
      throwsA(isA<BackupUnreadable>()),
    );
  });

  test('the status survives a restart', () async {
    await service.backupNow(passphrase: 'p', recoveryCode: 'r');

    final reopened = BackupService(
      database: database,
      folder: folder,
      deviceKey: deviceKey,
      storage: storage,
      scratchDirectory: scratch.path,
      databasePath: '${scratch.path}/live.db',
    );
    final status = await reopened.load();

    expect(status.lastWrittenAt, DateTime(2026, 12, 16, 10, 30));
    expect(status.lastSizeBytes, isNotNull);
    expect(status.hasEverWritten, isTrue);
  });
}
