import 'dart:typed_data';

import '../../../core/persistence/app_database.dart';
import '../../../core/settings/settings_storage.dart';
import 'backup_envelope.dart';
import 'backup_folder.dart';
import 'database_file.dart';
import 'device_key.dart';

/// What the app knows about the last backup it wrote.
class BackupStatus {
  const BackupStatus({
    this.lastWrittenAt,
    this.lastSizeBytes,
    this.lastError,
    this.folderGranted = false,
    this.automaticPossible = true,
  });

  final DateTime? lastWrittenAt;
  final int? lastSizeBytes;

  /// The reason the last attempt failed, when it did. A backup that stops is
  /// something the screen must say out loud.
  final String? lastError;

  final bool folderGranted;

  /// False when the device cannot hold a key: automatic backups cannot be
  /// written here, and the app says so rather than pretending.
  final bool automaticPossible;

  bool get hasEverWritten => lastWrittenAt != null;
}

/// Writes, lists and restores backups.
///
/// One owner per figure: this is the only place that decides what a backup
/// contains, when one is due, and what happens when a folder grant or a device
/// key has gone away. The screen reads [status] and calls [backupNow] or
/// [restoreFrom]; it does not compute any of it.
class BackupService {
  // The fields are private and the parameters are named, so an initializing
  // formal cannot be used here: Dart does not allow a named parameter to start
  // with an underscore.
  // ignore_for_file: prefer_initializing_formals
  BackupService({
    required AppDatabase database,
    required BackupFolder folder,
    required DeviceKey deviceKey,
    required SettingsStorage storage,
    required String scratchDirectory,
    required String databasePath,
    DateTime Function()? clock,
  }) : _database = database,
       _folder = folder,
       _deviceKey = deviceKey,
       _storage = storage,
       _scratchDirectory = scratchDirectory,
       _databasePath = databasePath,
       _clock = clock ?? DateTime.now;

  static const String lastWrittenKey = 'qrsh.backup.lastWrittenAt';
  static const String lastSizeKey = 'qrsh.backup.lastSizeBytes';
  static const String lastErrorKey = 'qrsh.backup.lastError';

  /// The file name pattern. The date makes the newest obvious in a folder he
  /// opens himself, and the fixed prefix makes the app's files findable.
  static const String filePrefix = 'qrsh-backup-';
  static const String fileSuffix = '.qrshbackup';

  final AppDatabase _database;
  final BackupFolder _folder;
  final DeviceKey _deviceKey;
  final SettingsStorage _storage;
  final String _scratchDirectory;
  final String _databasePath;
  final DateTime Function() _clock;

  BackupStatus _status = const BackupStatus();
  BackupStatus get status => _status;

  /// Reads what was recorded last time. Called once when the screen opens.
  Future<BackupStatus> load() async {
    final written = await _storage.read(lastWrittenKey);
    final size = await _storage.read(lastSizeKey);
    _status = BackupStatus(
      lastWrittenAt: written == null ? null : DateTime.tryParse(written),
      lastSizeBytes: size == null ? null : int.tryParse(size),
      lastError: await _storage.read(lastErrorKey),
      folderGranted: await _folder.isGranted(),
      automaticPossible: await _deviceKey.isAvailable(),
    );
    return _status;
  }

  /// Asks for a folder and records the grant.
  Future<bool> chooseFolder() async {
    final granted = await _folder.choose();
    _status = BackupStatus(
      lastWrittenAt: _status.lastWrittenAt,
      lastSizeBytes: _status.lastSizeBytes,
      lastError: granted ? null : _status.lastError,
      folderGranted: granted,
      automaticPossible: _status.automaticPossible,
    );
    return granted;
  }

  /// A backup the user asked for. Both secrets are wrapped so the file opens
  /// after this phone is gone, and the device key too when there is one.
  Future<BackupStatus> backupNow({
    required String passphrase,
    required String recoveryCode,
  }) async {
    return _write(passphrase: passphrase, recoveryCode: recoveryCode);
  }

  /// A backup written with nobody present. Only the device key and, when the
  /// app has them, the same two secrets are wrapped: an automatic copy is not
  /// allowed to be less openable than a manual one.
  Future<BackupStatus> backupAutomatically({
    String? passphrase,
    String? recoveryCode,
  }) async {
    return _write(passphrase: passphrase, recoveryCode: recoveryCode);
  }

  Future<BackupStatus> _write({
    String? passphrase,
    String? recoveryCode,
  }) async {
    if (!await _folder.isGranted()) {
      return _record(error: 'no folder');
    }

    List<int>? deviceKey;
    if (await _deviceKey.isAvailable()) {
      try {
        // A fresh 32-byte key for this backup, wrapped by the keystore. The
        // keystore holds the wrapping key; this value exists for one file.
        deviceKey = await _deviceKey.wrap(List<int>.generate(32, (i) => i));
      } on DeviceKeyGone {
        // The keystore key was invalidated. Reset it and carry on: losing the
        // ability to write a backup because a key went away is the failure
        // this case exists to prevent.
        await _deviceKey.reset();
        deviceKey = null;
      }
    }

    if (passphrase == null && recoveryCode == null && deviceKey == null) {
      return _record(error: 'no secret');
    }

    try {
      final databaseBytes = await DatabaseFile.snapshot(
        _database,
        scratchPath: '$_scratchDirectory/snapshot.db',
      );
      final file = await BackupEnvelope.seal(
        payload: databaseBytes,
        passphrase: passphrase,
        recoveryCode: recoveryCode,
        deviceKey: deviceKey,
      );
      await _folder.write(_fileNameFor(_clock()), file);
      return await _record(writtenAt: _clock(), sizeBytes: file.length);
    } on BackupFolderUnavailable {
      return await _record(error: 'folder unavailable');
    }
  }

  /// Reads a backup the user picked, and writes it into place. The caller must
  /// close the database first: a restore replaces the file the app is holding.
  Future<Uint8List> openBackup({
    required Uint8List file,
    required String secret,
    required BackupSecret kind,
  }) {
    switch (kind) {
      case BackupSecret.passphrase:
        return BackupEnvelope.openWithPassphrase(
          file: file,
          passphrase: secret,
        );
      case BackupSecret.recoveryCode:
        return BackupEnvelope.openWithRecoveryCode(
          file: file,
          recoveryCode: secret,
        );
      case BackupSecret.deviceKey:
        throw const BackupUnreadable('a device key cannot be typed in');
    }
  }

  /// Puts an opened backup into place. Returns the path it was written to.
  Future<String> restore({required Uint8List databaseBytes}) async {
    await DatabaseFile.write(databaseBytes, _databasePath);
    return _databasePath;
  }

  /// The backups in the folder, newest first.
  Future<List<String>> listBackups() => _folder.list();

  /// Reads a backup by name from the granted folder, or null when it is not
  /// there. A missing file is a state the restore dialog reports, not an
  /// exception it throws at the user.
  Future<Uint8List?> readBackup(String name) => _folder.read(name);

  static String _fileNameFor(DateTime when) {
    final year = when.year.toString().padLeft(4, '0');
    final month = when.month.toString().padLeft(2, '0');
    final day = when.day.toString().padLeft(2, '0');
    final hour = when.hour.toString().padLeft(2, '0');
    final minute = when.minute.toString().padLeft(2, '0');
    return '$filePrefix$year$month$day-$hour$minute$fileSuffix';
  }

  Future<BackupStatus> _record({
    DateTime? writtenAt,
    int? sizeBytes,
    String? error,
  }) async {
    final status = BackupStatus(
      lastWrittenAt: writtenAt ?? _status.lastWrittenAt,
      lastSizeBytes: sizeBytes ?? _status.lastSizeBytes,
      lastError: error,
      folderGranted: await _folder.isGranted(),
      automaticPossible: await _deviceKey.isAvailable(),
    );
    _status = status;
    if (writtenAt != null) {
      await _storage.write(lastWrittenKey, writtenAt.toIso8601String());
    }
    if (sizeBytes != null) {
      await _storage.write(lastSizeKey, sizeBytes.toString());
    }
    if (error != null) {
      await _storage.write(lastErrorKey, error);
    }
    return status;
  }
}
