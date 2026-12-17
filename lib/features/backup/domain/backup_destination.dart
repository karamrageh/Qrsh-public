import 'dart:typed_data';

/// What is known about a copy that is already in the account.
class RemoteCopy {
  const RemoteCopy({required this.name, this.modifiedAt, this.sizeBytes});

  final String name;
  final DateTime? modifiedAt;
  final int? sizeBytes;
}

/// Where copies are kept.
///
/// One implementation today: the app's own private folder in the account's
/// Drive, which no other app and no file browser can see. Nothing above this
/// interface knows that, which is what lets the rest be tested without a
/// network and what would let a different store be added without touching the
/// service.
abstract interface class BackupDestination {
  /// The copy named [name], or null when it is not there yet. This is how a
  /// fresh install finds out whether there is anything to restore.
  Future<RemoteCopy?> describe(String name);

  /// Writes [bytes] as [name], replacing what was there.
  Future<void> put(String name, Uint8List bytes);

  /// The bytes of [name], or null when it is not there.
  Future<Uint8List?> get(String name);
}

/// The copy's storage cannot be reached: no network, no permission, or the
/// service refused. A state to show, not a crash.
class BackupDestinationUnavailable implements Exception {
  const BackupDestinationUnavailable(this.reason);
  final String reason;

  @override
  String toString() => 'BackupDestinationUnavailable($reason)';
}
