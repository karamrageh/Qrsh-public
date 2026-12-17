import 'dart:convert';
import 'dart:typed_data';

import 'backup_seal.dart';

/// The key a copy is encrypted with, and how it travels.
///
/// The key is stored in the same private folder as the copy it opens, so any
/// phone signed in to the same account can read both. It is encoded with a
/// version so a later format can be told apart rather than read as a corrupt
/// key.
abstract final class BackupKey {
  static const int version = 1;

  /// Reads the key out of a key file. Throws [CopyUnreadable] for a file that
  /// is not a key, so a corrupt key is a state the screen can name instead of a
  /// crash.
  static Uint8List decode(Uint8List file) {
    try {
      final text = utf8.decode(file);
      final decoded = jsonDecode(text);
      if (decoded is! Map<String, Object?>) {
        throw const CopyUnreadable('key file is not an object');
      }
      if (decoded['v'] != version) {
        throw const CopyUnreadable('unknown key version');
      }
      final key = base64Decode(decoded['key']! as String);
      if (key.length != BackupSeal.keyBytes) {
        throw const CopyUnreadable('key is the wrong length');
      }
      return Uint8List.fromList(key);
    } on CopyUnreadable {
      rethrow;
    } catch (error) {
      throw CopyUnreadable('key file could not be read: $error');
    }
  }

  /// The bytes of a key file for [key].
  static Uint8List encode(List<int> key) {
    if (key.length != BackupSeal.keyBytes) {
      throw ArgumentError.value(key.length, 'key', 'a copy key is 32 bytes');
    }
    return Uint8List.fromList(
      utf8.encode(jsonEncode({'v': version, 'key': base64Encode(key)})),
    );
  }
}
