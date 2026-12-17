import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

/// Thrown when a copy cannot be opened: the wrong key, or a file that has been
/// altered. The two are one error on purpose. Telling them apart would tell an
/// attacker which half they got right, and the app has nothing useful to do
/// with the difference.
class CopyUnreadable implements Exception {
  const CopyUnreadable(this.reason);
  final String reason;

  @override
  String toString() => 'CopyUnreadable($reason)';
}

/// The encrypted container a copy is written into.
///
/// One random 256-bit key encrypts the payload with AES-256-GCM. That key does
/// not live in the file: it lives in the account's own private folder, so the
/// phone that restores the copy can fetch it, and the phone that wrote it is not
/// special. What protects the copy is the Google account it sits in, which is
/// what the screen says out loud.
abstract final class BackupSeal {
  /// Format 3. The version is in the file so a future format can be told apart
  /// instead of failing as "wrong key".
  static const List<int> magic = [0x51, 0x52, 0x53, 0x48, 0x42, 0x4B, 0x03];

  static const int keyBytes = 32;
  static const int _nonceBytes = 12;
  static const int _tagBytes = 16;

  static final AesGcm _aes = AesGcm.with256bits();

  /// A fresh data key. The only thing that ever needs to stay secret, and it is
  /// kept by the account rather than by a person.
  static Uint8List generateKey([Random? random]) {
    final rng = random ?? Random.secure();
    return Uint8List.fromList(
      List<int>.generate(keyBytes, (_) => rng.nextInt(256)),
    );
  }

  /// Encrypts [payload] under [key]. The nonce is random and carried in the
  /// file: reusing one would break GCM, so it is never derived from the data.
  static Future<Uint8List> seal({
    required List<int> payload,
    required List<int> key,
    Random? random,
  }) async {
    if (key.length != keyBytes) {
      throw ArgumentError.value(key.length, 'key', 'a copy key is 32 bytes');
    }
    final rng = random ?? Random.secure();
    final nonce = List<int>.generate(_nonceBytes, (_) => rng.nextInt(256));
    final box = await _aes.encrypt(
      payload,
      secretKey: SecretKey(key),
      nonce: nonce,
    );
    final out = BytesBuilder(copy: false)
      ..add(magic)
      ..add(nonce)
      ..add(box.cipherText)
      ..add(box.mac.bytes);
    return out.toBytes();
  }

  /// Opens what [seal] produced. Throws [BackupUnreadable] for a file that is
  /// not a copy, was cut short, or does not open under [key].
  static Future<Uint8List> open({
    required Uint8List file,
    required List<int> key,
  }) async {
    if (key.length != keyBytes) {
      throw ArgumentError.value(key.length, 'key', 'a copy key is 32 bytes');
    }
    final header = magic.length + _nonceBytes;
    if (file.length < header + _tagBytes) {
      throw const CopyUnreadable('shorter than a copy');
    }
    for (var i = 0; i < magic.length; i++) {
      if (file[i] != magic[i]) throw const CopyUnreadable('not a copy');
    }
    final nonce = file.sublist(magic.length, header);
    final cipherText = file.sublist(header, file.length - _tagBytes);
    final mac = file.sublist(file.length - _tagBytes);
    try {
      final clear = await _aes.decrypt(
        SecretBox(cipherText, nonce: nonce, mac: Mac(mac)),
        secretKey: SecretKey(key),
      );
      return Uint8List.fromList(clear);
    } on SecretBoxAuthenticationError {
      throw const CopyUnreadable('wrong key or altered file');
    }
  }
}
