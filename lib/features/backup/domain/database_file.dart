import 'dart:io';
import 'dart:typed_data';

import '../../../core/persistence/app_database.dart';

/// The ledger as one file: copied out for a backup, written back for a restore.
///
/// A backup is the database file itself, not rows re-inserted through a second
/// connection. Re-inserting is what an earlier attempt did, and it failed for
/// the reason a restore cannot be a hot swap: SQLite gives each connection its
/// own view, and an in-memory database is per connection, so the writes landed
/// somewhere the app was not reading. A restore that leaves the old connection
/// holding the old file is not a restore, so this path is always: close, write
/// the file, open again.
abstract final class DatabaseFile {
  /// A consistent copy of the live database, taken with `VACUUM INTO` so it is
  /// a complete database rather than a file copied mid-write.
  static Future<Uint8List> snapshot(
    AppDatabase database, {
    required String scratchPath,
  }) async {
    final scratch = File(scratchPath);
    if (scratch.existsSync()) scratch.deleteSync();
    await scratch.parent.create(recursive: true);
    // VACUUM INTO takes a literal path, not a bound parameter, so the path is
    // quoted here. It is built by the app from its own temporary directory and
    // never from anything the user typed.
    final escaped = scratchPath.replaceAll("'", "''");
    await database.customStatement("VACUUM INTO '$escaped'");
    final bytes = await scratch.readAsBytes();
    if (scratch.existsSync()) scratch.deleteSync();
    return bytes;
  }

  /// Writes a database file into place. The caller must have closed the live
  /// database first: writing under an open connection leaves the old file
  /// handle in charge and the restore appears to do nothing.
  static Future<void> write(Uint8List bytes, String path) async {
    final file = File(path);
    await file.parent.create(recursive: true);
    final temp = File('$path.restoring');
    await temp.writeAsBytes(bytes, flush: true);
    // Rename over the old file rather than truncating it in place, so a crash
    // during a restore leaves either the old ledger or the new one, never half
    // of each.
    await temp.rename(path);
  }
}
