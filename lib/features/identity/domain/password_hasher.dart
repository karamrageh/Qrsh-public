import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

/// Turns a passcode into something that can be kept on the device.
///
/// This is PBKDF2-HMAC-SHA256 with a per-account salt. It is deliberately slow:
/// the cost is paid once when a person signs in, and it is what stops a copied
/// preferences file from yielding the passcode quickly.
///
/// What it is not: encryption of the records. The database is a plain SQLite
/// file, so this hash protects the passcode, not the money data. Encrypting the
/// database at rest is a separate decision with its own migration.
abstract interface class PasswordHasher {
  /// A fresh random salt, base64url encoded.
  String newSalt();

  /// The base64url encoded derived key for [password] under [salt].
  String hash(String password, String salt);

  /// Compares two derived keys without leaking where they first differ.
  bool matches(String expected, String actual);
}

class Pbkdf2Hasher implements PasswordHasher {
  const Pbkdf2Hasher({this.iterations = 60000, this.saltBytes = 16});

  /// Tuned for a phone: enough work to make a dictionary attack expensive,
  /// little enough that unlocking the app stays under a fifth of a second.
  final int iterations;
  final int saltBytes;

  @override
  String newSalt() {
    final random = Random.secure();
    final bytes = List<int>.generate(saltBytes, (_) => random.nextInt(256));
    return base64UrlEncode(bytes);
  }

  @override
  String hash(String password, String salt) {
    final key = utf8.encode(password);
    final saltValue = base64Url.decode(salt);
    // One block is enough: SHA-256 produces 32 bytes and the derived key is 32.
    var block = Hmac(
      sha256,
      key,
    ).convert(<int>[...saltValue, 0, 0, 0, 1]).bytes;
    final derived = Uint8List.fromList(block);
    for (var round = 1; round < iterations; round++) {
      block = Hmac(sha256, key).convert(block).bytes;
      for (var i = 0; i < derived.length; i++) {
        derived[i] ^= block[i];
      }
    }
    return base64UrlEncode(derived);
  }

  @override
  bool matches(String expected, String actual) {
    if (expected.length != actual.length) return false;
    var difference = 0;
    for (var i = 0; i < expected.length; i++) {
      difference |= expected.codeUnitAt(i) ^ actual.codeUnitAt(i);
    }
    return difference == 0;
  }
}
