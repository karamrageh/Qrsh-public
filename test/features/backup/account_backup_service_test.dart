import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qrsh/core/persistence/app_database.dart';
import 'package:qrsh/core/settings/app_settings_controller.dart';
import 'package:qrsh/core/settings/settings_storage.dart';
import 'package:qrsh/features/backup/domain/account_backup_service.dart';
import 'package:qrsh/features/backup/domain/backup_account.dart';
import 'package:qrsh/features/backup/domain/backup_destination.dart';
import 'package:qrsh/features/finance/domain/entities/account.dart';
import 'package:qrsh/features/finance/finance_service.dart';

/// An account that does exactly what a test tells it to, including refusing.
class _Account implements BackupAccount {
  String? email;
  bool refuse = false;
  BackupAccountRefused? refusal;
  int signInCalls = 0;
  int signOutCalls = 0;

  @override
  Future<String?> currentEmail() async => email;

  @override
  Future<String> signIn() async {
    signInCalls++;
    final refused = refusal;
    if (refused != null) throw refused;
    if (refuse) {
      throw const BackupAccountRefused(
        'backed out',
        kind: SignInRefusal.canceled,
      );
    }
    email = 'him@example.com';
    return email!;
  }

  @override
  Future<void> signOut() async {
    signOutCalls++;
    email = null;
  }

  @override
  Future<Map<String, String>> authorizationHeaders() async => {
    'Authorization': 'Bearer test',
  };
}

/// The account's storage, in memory: the same three operations, without a
/// network, so every state can be reached on purpose.
class _Destination implements BackupDestination {
  final Map<String, Uint8List> files = {};
  final Map<String, DateTime> times = {};
  bool offline = false;
  bool hang = false;
  int puts = 0;

  @override
  Future<RemoteCopy?> describe(String name) async {
    if (hang) return Completer<RemoteCopy?>().future;
    if (offline) throw const BackupDestinationUnavailable('offline');
    final bytes = files[name];
    if (bytes == null) return null;
    return RemoteCopy(
      name: name,
      modifiedAt: times[name],
      sizeBytes: bytes.length,
    );
  }

  @override
  Future<Uint8List?> get(String name) async {
    if (hang) return Completer<Uint8List?>().future;
    if (offline) throw const BackupDestinationUnavailable('offline');
    return files[name];
  }

  @override
  Future<void> put(String name, Uint8List bytes) async {
    if (offline) throw const BackupDestinationUnavailable('offline');
    puts++;
    files[name] = bytes;
    times[name] = DateTime(2026, 12, 17, 9, 30);
  }
}

void main() {
  late Directory scratch;
  late AppDatabase database;
  late FinanceService finance;
  late _Account account;
  late _Destination destination;
  late InMemorySettingsStorage storage;

  Future<AccountBackupService> build() async {
    return AccountBackupService(
      database: database,
      account: account,
      destination: destination,
      storage: storage,
      scratchDirectory: scratch.path,
      databasePath: '${scratch.path}/live.db',
      clock: () => DateTime(2026, 12, 17, 9, 30),
    );
  }

  setUp(() async {
    scratch = Directory.systemTemp.createTempSync('qrsh_account_backup_');
    database = AppDatabase(NativeDatabase(File('${scratch.path}/live.db')));
    final settings = AppSettingsController(storage: InMemorySettingsStorage());
    await settings.load();
    finance = FinanceService(database: database, settings: settings);
    await finance.initialize();
    final cash = await finance.createAccount(
      name: 'Cash',
      type: AccountType.cash,
    );
    await finance.addIncome(
      accountId: cash.id,
      categoryId: 'cat-income',
      amountMinorUnits: 250000,
    );
    account = _Account();
    destination = _Destination();
    storage = InMemorySettingsStorage();
  });

  tearDown(() async {
    await finance.close();
    if (scratch.existsSync()) scratch.deleteSync(recursive: true);
  });

  test(
    'with nobody signed in there is nowhere to write, and it says so',
    () async {
      final service = await build();

      final status = await service.backupNow();

      expect(status.failure, BackupFailure.notSignedIn);
      expect(destination.puts, 0);
    },
  );

  test('an automatic copy never asks anyone to sign in', () async {
    final service = await build();

    final status = await service.backupAutomatically();

    expect(status.failure, BackupFailure.notSignedIn);
    expect(account.signInCalls, 0);
  });

  test('a copy lands in the account with its key beside it', () async {
    account.email = 'him@example.com';
    final service = await build();
    await service.load();

    final status = await service.backupNow();

    expect(status.failure, isNull);
    expect(status.lastWrittenAt, DateTime(2026, 12, 17, 9, 30));
    expect(status.hasCopy, isTrue);
    expect(
      destination.files.keys,
      containsAll([
        AccountBackupService.copyName,
        AccountBackupService.keyName,
      ]),
    );
    expect(
      destination.files[AccountBackupService.copyName]!.length,
      status.lastSizeBytes,
    );
  });

  test('a second copy keeps the key it already has', () async {
    account.email = 'him@example.com';
    final service = await build();
    await service.load();
    await service.backupNow();
    final firstKey = destination.files[AccountBackupService.keyName]!;

    await service.backupNow();

    expect(destination.files[AccountBackupService.keyName], firstKey);
  });

  test('a restore puts the ledger back on this phone', () async {
    account.email = 'him@example.com';
    final service = await build();
    await service.load();
    await service.backupNow();
    final copy = destination.files[AccountBackupService.copyName]!;
    expect(copy, isNotEmpty);

    await finance.close();
    File('${scratch.path}/live.db').deleteSync();

    final restored = await service.restore();

    expect(restored, '${scratch.path}/live.db');
    final reopened = AppDatabase(
      NativeDatabase(File('${scratch.path}/live.db')),
    );
    final settings = AppSettingsController(storage: InMemorySettingsStorage());
    await settings.load();
    finance = FinanceService(database: reopened, settings: settings);
    await finance.initialize();
    expect(finance.accounts, hasLength(1));
    expect(finance.accounts.single.name, 'Cash');
  });

  test('a restore with nothing in the account says there is nothing', () async {
    account.email = 'him@example.com';
    final service = await build();
    await service.load();

    final restored = await service.restore();

    expect(restored, isNull);
    expect(service.status.failure, BackupFailure.noCopy);
  });

  test('a copy written on another phone is found by a fresh install', () async {
    account.email = 'him@example.com';
    final first = await build();
    await first.load();
    await first.backupNow();

    // A new install: same account, same storage, nothing local.
    final second = await build();
    final status = await second.load();

    expect(status.signedInAs, 'him@example.com');
    expect(status.lastWrittenAt, DateTime(2026, 12, 17, 9, 30));
    expect(status.lastSizeBytes, greaterThan(0));
  });

  test('an unreachable account is a reason, not a stuck screen', () async {
    account.email = 'him@example.com';
    final service = await build();
    await service.load();
    destination.offline = true;

    final status = await service.backupNow();

    expect(status.failure, BackupFailure.unreachable);
    expect(status.lastWrittenAt, isNull);
  });

  test('a success clears the failure the screen was showing', () async {
    account.email = 'him@example.com';
    final service = await build();
    await service.load();
    destination.offline = true;
    await service.backupNow();
    expect(service.status.failure, BackupFailure.unreachable);

    destination.offline = false;
    final status = await service.backupNow();

    expect(status.failure, isNull);
  });

  test('a copy whose key does not fit is unreadable, not a crash', () async {
    account.email = 'him@example.com';
    final service = await build();
    await service.load();
    await service.backupNow();
    // The key of another account: the file opens under nothing we have.
    destination.files[AccountBackupService.keyName] = Uint8List.fromList(
      List<int>.generate(32, (i) => i + 1),
    );

    final restored = await service.restore();

    expect(restored, isNull);
    expect(service.status.failure, BackupFailure.unreadable);
  });

  test(
    'a copy that never answers fails with a reason, not a spinner',
    () async {
      account.email = 'him@example.com';
      final service = AccountBackupService(
        database: database,
        account: account,
        destination: destination,
        storage: storage,
        scratchDirectory: scratch.path,
        databasePath: '${scratch.path}/live.db',
        clock: () => DateTime(2026, 12, 17, 9, 30),
        deadline: const Duration(milliseconds: 50),
      );
      await service.load();
      destination.hang = true;

      final status = await service.backupNow();

      // The screen shows a reason he can read and report. It never spins.
      expect(status.failure, BackupFailure.unreachable);
    },
  );

  test('a screen that opens while the account hangs still opens', () async {
    account.email = 'him@example.com';
    destination.hang = true;
    final service = AccountBackupService(
      database: database,
      account: account,
      destination: destination,
      storage: storage,
      scratchDirectory: scratch.path,
      databasePath: '${scratch.path}/live.db',
      clock: () => DateTime(2026, 12, 17, 9, 30),
      deadline: const Duration(milliseconds: 50),
    );

    final status = await service.load();

    expect(status.signedInAs, 'him@example.com');
    expect(status.hasCopy, isFalse);
  });

  test('a failure names the step and keeps the words', () async {
    account.email = 'him@example.com';
    final service = await build();
    await service.load();
    destination.offline = true;

    final status = await service.backupNow();

    expect(status.failure, BackupFailure.unreachable);
    expect(status.failedStep, BackupStep.write);
    // The exception's own text, so the screen can show it verbatim.
    expect(status.details, contains('offline'));
  });

  test('a load that cannot reach the store says so, and why', () async {
    account.email = 'him@example.com';
    destination.offline = true;
    final service = await build();

    final status = await service.load();

    expect(status.failure, BackupFailure.unreachable);
    expect(status.failedStep, BackupStep.load);
    expect(status.details, contains('offline'));
  });

  test('a success clears the step and the words with the failure', () async {
    account.email = 'him@example.com';
    final service = await build();
    await service.load();
    destination.offline = true;
    await service.backupNow();

    destination.offline = false;
    final status = await service.backupNow();

    expect(status.failure, isNull);
    expect(status.failedStep, isNull);
    expect(status.details, isNull);
  });

  test('a copy is written by itself when the last one is old', () async {
    account.email = 'him@example.com';
    final service = await build();
    await service.load();
    await service.backupNow();
    final firstKey = destination.files[AccountBackupService.keyName]!;

    // The clock in build() is the same instant as the copy, so nothing is due.
    final fresh = await service.backupIfDue();
    expect(fresh.lastWrittenAt, DateTime(2026, 12, 17, 9, 30));

    final due = await AccountBackupService(
      database: database,
      account: account,
      destination: destination,
      storage: storage,
      scratchDirectory: scratch.path,
      databasePath: '${scratch.path}/live.db',
      clock: () => DateTime(2026, 12, 18, 9, 30),
    ).backupIfDue();

    expect(due.failure, isNull);
    expect(due.lastWrittenAt, DateTime(2026, 12, 18, 9, 30));
    expect(destination.files[AccountBackupService.keyName], firstKey);
  });

  test('an automatic copy does not run when nobody is signed in', () async {
    final service = await build();

    final status = await service.backupIfDue();

    expect(status.failure, isNull);
    expect(destination.puts, 0);
    expect(account.signInCalls, 0);
  });

  test(
    'signing in records the account, signing out forgets it here only',
    () async {
      final service = await build();

      final signedIn = await service.signIn();
      expect(signedIn.signedInAs, 'him@example.com');

      final signedOut = await service.signOut();
      expect(signedOut.signedInAs, isNull);
      expect(account.signOutCalls, 1);
      // Signing out forgets the account on this phone. The copy stays in the
      // account, and nothing here deletes it.
      expect(destination.files, isNotEmpty);
    },
  );

  test('signing in writes the first copy without a second button', () async {
    final service = await build();

    final status = await service.signIn();

    expect(status.signedInAs, 'him@example.com');
    expect(status.failure, isNull);
    expect(status.hasCopy, isTrue);
    expect(destination.files[AccountBackupService.copyName], isNotNull);
  });

  test('a sign-in that fails says which problem it was', () async {
    account.email = 'him@example.com';
    account.refusal = const BackupAccountRefused(
      'no network',
      kind: SignInRefusal.noNetwork,
    );
    final service = await build();

    expect((await service.signIn()).failure, BackupFailure.signInNoNetwork);

    account.refusal = const BackupAccountRefused(
      'access blocked',
      kind: SignInRefusal.notAllowed,
    );
    expect((await service.signIn()).failure, BackupFailure.signInNotAllowed);
  });

  test('backing out of the sign-in sheet is not a failure card', () async {
    account.refuse = true;
    final service = await build();

    final status = await service.signIn();

    expect(status.failure, isNull);
    expect(status.signedInAs, isNull);
  });
}
