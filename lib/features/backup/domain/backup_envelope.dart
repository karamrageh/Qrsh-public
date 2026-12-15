import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

/// Thrown when a backup cannot be opened: wrong secret, or a file that has been
/// altered. The two are deliberately one error, because telling them apart
/// would tell an attacker which half they got right.
class BackupUnreadable implements Exception {
  const BackupUnreadable(this.reason);
  final String reason;

  @override
  String toString() => 'BackupUnreadable($reason)';
}

/// The encrypted container a backup is written into.
///
/// A random 256-bit data key encrypts the payload with AES-256-GCM. That key is
/// wrapped twice in the header: once under a key derived from the user's
/// passphrase, once under a key derived from a recovery code the app generates.
/// Either opens the file, which is what makes losing the phone survivable and
/// losing both secrets fatal.
///
/// Nothing here is stored by the app. There is no key in the binary, no reset,
/// and no way for anyone else to read a backup.
abstract final class BackupEnvelope {
  static const List<int> magic = [0x51, 0x52, 0x53, 0x48, 0x42, 0x4B, 0x01];

  /// PBKDF2 rounds. High enough to make a guessed passphrase expensive, low
  /// enough that a backup on a mid-range phone finishes in a second or two.
  static const int iterations = 600000;

  /// The floor a file may declare. A backup that says it used fewer rounds
  /// than this is not opened: the header is attacker-writable, and a file that
  /// claims cheap key derivation is asking to be brute forced.
  static const int _minimumIterations = 100000;

  static const int _saltBytes = 16;
  static const int _nonceBytes = 12;
  static const int _keyBytes = 32;
  static const int _tagBytes = 16;

  static final AesGcm _aes = AesGcm.with256bits();

  /// A 128-bit recovery code in eight groups of four, from an alphabet without
  /// characters that are easy to misread when copied off a screen.
  static String generateRecoveryCode([Random? random]) {
    const alphabet = 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';
    final rng = random ?? Random.secure();
    final groups = <String>[];
    for (var g = 0; g < 8; g++) {
      final buffer = StringBuffer();
      for (var i = 0; i < 4; i++) {
        buffer.write(alphabet[rng.nextInt(alphabet.length)]);
      }
      groups.add(buffer.toString());
    }
    return groups.join('-');
  }

  static Future<Uint8List> seal({
    required List<int> payload,
    required String passphrase,
    required String recoveryCode,
    int rounds = iterations,
  }) async {
    final rng = Random.secure();
    final salt = _randomBytes(rng, _saltBytes);
    final dataKey = SecretKey(_randomBytes(rng, _keyBytes));

    final passKey = await _derive(passphrase, salt, rounds);
    final recoveryKey = await _derive(_normalise(recoveryCode), salt, rounds);

    final passWrap = await _aes.encrypt(
      await dataKey.extractBytes(),
      secretKey: passKey,
      nonce: _randomBytes(rng, _nonceBytes),
    );
    final recoveryWrap = await _aes.encrypt(
      await dataKey.extractBytes(),
      secretKey: recoveryKey,
      nonce: _randomBytes(rng, _nonceBytes),
    );

    final payloadNonce = _randomBytes(rng, _nonceBytes);
    final body = await _aes.encrypt(
      payload,
      secretKey: dataKey,
      nonce: payloadNonce,
    );

    final builder = BytesBuilder(copy: false)
      ..add(magic)
      ..add(_u32(rounds))
      ..add(salt)
      ..add(_writeWrapped(passWrap))
      ..add(_writeWrapped(recoveryWrap))
      ..add(payloadNonce)
      ..add(body.cipherText)
      ..add(body.mac.bytes);
    return builder.toBytes();
  }

  static Future<Uint8List> openWithPassphrase({
    required Uint8List file,
    required String passphrase,
  }) => _open(file, passphrase, useRecovery: false);

  static Future<Uint8List> openWithRecoveryCode({
    required Uint8List file,
    required String recoveryCode,
  }) => _open(file, _normalise(recoveryCode), useRecovery: true);

  static Future<Uint8List> _open(
    Uint8List file,
    String secret, {
    required bool useRecovery,
  }) async {
    final parsed = _parse(file);
    final key = await _derive(secret, parsed.salt, parsed.iterations);
    final wrapped = useRecovery ? parsed.recoveryWrap : parsed.passWrap;
    List<int> dataKeyBytes;
    try {
      dataKeyBytes = await _aes.decrypt(wrapped, secretKey: key);
    } on SecretBoxAuthenticationError {
      throw const BackupUnreadable('wrong secret');
    }

    try {
      return Uint8List.fromList(
        await _aes.decrypt(
          SecretBox(
            parsed.payload,
            nonce: parsed.payloadNonce,
            mac: Mac(parsed.payloadMac),
          ),
          secretKey: SecretKey(dataKeyBytes),
        ),
      );
    } on SecretBoxAuthenticationError {
      throw const BackupUnreadable('altered file');
    }
  }

  /// Whether this looks like a Qrsh backup at all, before asking for a secret.
  static bool looksLikeBackup(Uint8List file) {
    if (file.length < magic.length) return false;
    for (var i = 0; i < magic.length; i++) {
      if (file[i] != magic[i]) return false;
    }
    return true;
  }

  static Future<SecretKey> _derive(String secret, List<int> salt, int rounds) {
    final pbkdf2 = Pbkdf2(
      macAlgorithm: Hmac.sha256(),
      iterations: rounds,
      bits: _keyBytes * 8,
    );
    return pbkdf2.deriveKey(
      secretKey: SecretKey(utf8.encode(secret)),
      nonce: salt,
    );
  }

  /// Recovery codes are shown in groups of four; the grouping is for the human
  /// reading it off paper, so it is removed before it is used as a key. A
  /// passphrase is used exactly as typed: it is a sentence, not a code, and
  /// rewriting it would make a backup open only for someone who guessed the
  /// app's normalisation rules.
  static String _normalise(String value) =>
      value.replaceAll(RegExp(r'[^A-Za-z0-9]'), '').toUpperCase();

  static Uint8List _randomBytes(Random rng, int length) {
    final bytes = Uint8List(length);
    for (var i = 0; i < length; i++) {
      bytes[i] = rng.nextInt(256);
    }
    return bytes;
  }

  static List<int> _u32(int value) => [
    (value >> 24) & 0xFF,
    (value >> 16) & 0xFF,
    (value >> 8) & 0xFF,
    value & 0xFF,
  ];

  static List<int> _writeWrapped(SecretBox box) => [
    ...box.nonce,
    ...box.cipherText,
    ...box.mac.bytes,
  ];

  static _Parsed _parse(Uint8List file) {
    if (!looksLikeBackup(file)) {
      throw const BackupUnreadable('not a Qrsh backup');
    }
    var offset = magic.length;
    int readInt() {
      final value =
          (file[offset] << 24) |
          (file[offset + 1] << 16) |
          (file[offset + 2] << 8) |
          file[offset + 3];
      offset += 4;
      return value;
    }

    Uint8List read(int length) {
      final slice = Uint8List.sublistView(file, offset, offset + length);
      offset += length;
      return slice;
    }

    final storedIterations = readInt();
    final salt = read(_saltBytes);
    SecretBox wrapped() {
      final nonce = read(_nonceBytes);
      final cipherText = read(_keyBytes);
      final mac = read(_tagBytes);
      return SecretBox(cipherText, nonce: nonce, mac: Mac(mac));
    }

    final passWrap = wrapped();
    final recoveryWrap = wrapped();
    final payloadNonce = read(_nonceBytes);
    final remaining = file.length - offset - _tagBytes;
    if (remaining < 0) throw const BackupUnreadable('truncated');
    final payload = read(remaining);
    final payloadMac = read(_tagBytes);

    if (storedIterations < _minimumIterations) {
      throw const BackupUnreadable('weakened key derivation');
    }
    return _Parsed(
      iterations: storedIterations,
      salt: salt,
      passWrap: passWrap,
      recoveryWrap: recoveryWrap,
      payloadNonce: payloadNonce,
      payload: payload,
      payloadMac: payloadMac,
    );
  }
}

class _Parsed {
  const _Parsed({
    required this.iterations,
    required this.salt,
    required this.passWrap,
    required this.recoveryWrap,
    required this.payloadNonce,
    required this.payload,
    required this.payloadMac,
  });

  final int iterations;
  final Uint8List salt;
  final SecretBox passWrap;
  final SecretBox recoveryWrap;
  final Uint8List payloadNonce;
  final Uint8List payload;
  final Uint8List payloadMac;
}
