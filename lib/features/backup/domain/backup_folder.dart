import 'package:flutter/services.dart';

/// Where backups are written.
///
/// The user picks a folder once, through the system picker, and the app keeps
/// that grant. Nothing here decides the destination: a granted tree can be his
/// Drive, his SD card, or a folder on the phone, and moving it off Drive means
/// picking another folder.
abstract interface class BackupFolder {
  /// Whether a folder is granted and still reachable. A grant can be revoked or
  /// the folder removed, and a backup that silently stops is worse than none.
  Future<bool> isGranted();

  /// Asks the user to pick a folder. Returns false when they back out.
  Future<bool> choose();

  /// Writes [bytes] as [name] in the granted folder, replacing any earlier
  /// file of that name.
  Future<void> write(String name, Uint8List bytes);

  /// Reads a file the app wrote, or null when it is not there.
  Future<Uint8List?> read(String name);

  /// The names of the backups currently in the folder, newest first.
  Future<List<String>> list();
}

/// The folder grant is gone: revoked in system settings, or the folder was
/// deleted. This is a state to show, not an error to log.
class BackupFolderUnavailable implements Exception {
  const BackupFolderUnavailable(this.reason);
  final String reason;

  @override
  String toString() => 'BackupFolderUnavailable($reason)';
}

/// The Android implementation, over a method channel to the storage access
/// framework with a persisted tree permission.
class PlatformBackupFolder implements BackupFolder {
  const PlatformBackupFolder({MethodChannel? channel})
    : _channel = channel ?? const MethodChannel('com.qrsh.qrsh/backup_folder');

  final MethodChannel _channel;

  @override
  Future<bool> isGranted() async {
    try {
      return await _channel.invokeMethod<bool>('isGranted') ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  @override
  Future<bool> choose() async {
    try {
      return await _channel.invokeMethod<bool>('choose') ?? false;
    } on MissingPluginException {
      throw const BackupFolderUnavailable('no folder picker on this platform');
    } on PlatformException catch (error) {
      throw BackupFolderUnavailable(error.code);
    }
  }

  @override
  Future<void> write(String name, Uint8List bytes) async {
    try {
      await _channel.invokeMethod<bool>('write', {
        'name': name,
        'bytes': bytes,
      });
    } on MissingPluginException {
      throw const BackupFolderUnavailable('no folder on this platform');
    } on PlatformException catch (error) {
      throw BackupFolderUnavailable(error.code);
    }
  }

  @override
  Future<Uint8List?> read(String name) async {
    try {
      return await _channel.invokeMethod<Uint8List>('read', {'name': name});
    } on MissingPluginException {
      return null;
    } on PlatformException catch (error) {
      throw BackupFolderUnavailable(error.code);
    }
  }

  @override
  Future<List<String>> list() async {
    try {
      return await _channel.invokeListMethod<String>('list') ?? const [];
    } on MissingPluginException {
      return const [];
    } on PlatformException catch (error) {
      throw BackupFolderUnavailable(error.code);
    }
  }
}
