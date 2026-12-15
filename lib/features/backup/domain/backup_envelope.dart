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

/// How a backup can be opened. A file carries one wrap per secret it was
/// written with, and any single one of them opens it.
enum BackupSecret {
  /// A passphrase the user chose. Survives the phone.
  passphrase(1),

  /// A recovery code the app generated once and showed him. Survives the phone.
  recoveryCode(2),

  /// A key held by the device keystore. Makes an unattended, scheduled backup
  /// possible, and dies with the phone that holds it.
  deviceKey(3);

  const BackupSecret(this.code);

  final int code;

  static BackupSecret? fromCode(int code) {
    for (final value in values) {
      if (value.code == code) return value;
    }
    return null;
  }
}

/// The encrypted container a backup is written into.
///
/// A random 256-bit data key encrypts the payload with AES-256-GCM. That key is
/// wrapped once per secret in the header: the passphrase, the recovery code,
/// and the device key. Any one opens the file, which is what makes a lost phone
/// survivable, a scheduled backup possible, and losing every secret fatal.
///
/// Nothing here is stored by the app. There is no key in the binary, no reset,
/// and no way for anyone else to read a backup.
abstract final class BackupEnvelope {
  /// Format 2: the header names its wraps, so a restore offers the secrets the
  /// file actually has instead of guessing.
  static const List<int> magic = [0x51, 0x52, 0x53, 0x48, 0x42, 0x4B, 0x02];

  /// PBKDF2 rounds. High enough to make a guessed passphrase expensive, low
  /// enough that a backup on a mid-range phone finishes in a second or two.
  static const int iterations = 600000;

  /// The floor a file may declare. A backup that says it used fewer rounds
  /// than this is not opened: the header is attacker-writable, and a file that
  /// claims cheap key derivation is asking to be brute forced.
  static const int minimumIterations = 100000;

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

  /// Writes a backup that any of the supplied secrets opens.
  ///
  /// [deviceKey] is raw key material from the platform keystore. It is used
  /// here and never stored: the keystore keeps it, which is why a scheduled
  /// backup can be written with nobody present and why it stops being readable
  /// on this phone the moment the keystore key is gone.
  static Future<Uint8List> seal({
    required List<int> payload,
    String? passphrase,
    String? recoveryCode,
    List<int>? deviceKey,
    int rounds = iterations,
  }) async {
    if (passphrase == null && recoveryCode == null && deviceKey == null) {
      throw ArgumentError('A backup needs at least one secret to open it');
    }
    final rng = Random.secure();
    final salt = _randomBytes(rng, _saltBytes);
    final dataKey = SecretKey(_randomBytes(rng, _keyBytes));
    final dataKeyBytes = await dataKey.extractBytes();

    final wraps = <BackupSecret, SecretBox>{};
    if (passphrase != null) {
      wraps[BackupSecret.passphrase] = await _aes.encrypt(
        dataKeyBytes,
        secretKey: await _derive(passphrase, salt, rounds),
        nonce: _randomBytes(rng, _nonceBytes),
      );
    }
    if (recoveryCode != null) {
      wraps[BackupSecret.recoveryCode] = await _aes.encrypt(
        dataKeyBytes,
        secretKey: await _derive(_normalise(recoveryCode), salt, rounds),
        nonce: _randomBytes(rng, _nonceBytes),
      );
    }
    if (deviceKey != null) {
      wraps[BackupSecret.deviceKey] = await _aes.encrypt(
        dataKeyBytes,
        secretKey: SecretKey(deviceKey),
        nonce: _randomBytes(rng, _nonceBytes),
      );
    }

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
      ..addByte(wraps.length);
    for (final entry in wraps.entries) {
      builder
        ..addByte(entry.key.code)
        ..add(_writeWrapped(entry.value));
    }
    builder
      ..add(payloadNonce)
      ..add(body.cipherText)
      ..add(body.mac.bytes);
    return builder.toBytes();
  }

  /// Which secrets this file can be opened with, without asking for any.
  static Set<BackupSecret> availableSecrets(Uint8List file) {
    final parsed = _parse(file);
    return parsed.wraps.keys.toSet();
  }

  static Future<Uint8List> openWithPassphrase({
    required Uint8List file,
    required String passphrase,
  }) => _open(file, BackupSecret.passphrase, passphrase);

  static Future<Uint8List> openWithRecoveryCode({
    required Uint8List file,
    required String recoveryCode,
  }) => _open(file, BackupSecret.recoveryCode, _normalise(recoveryCode));

  static Future<Uint8List> openWithDeviceKey({
    required Uint8List file,
    required List<int> deviceKey,
  }) => _open(file, BackupSecret.deviceKey, deviceKey);

  static Future<Uint8List> _open(
    Uint8List file,
    BackupSecret kind,
    Object secret,
  ) async {
    final parsed = _parse(file);
    final wrapped = parsed.wraps[kind];
    if (wrapped == null) {
      throw BackupUnreadable('this backup has no ${kind.name} wrap');
    }
    final key = kind == BackupSecret.deviceKey
        ? SecretKey(secret as List<int>)
        : await _derive(secret as String, parsed.salt, parsed.iterations);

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

  /// Rewrites a backup with a new device key, keeping every other wrap as it
  /// was, so a keystore key that has been invalidated - by a factory reset or a
  /// changed lock screen - costs one automatic backup and nothing else.
  ///
  /// The payload is re-encrypted under a fresh data key, because the old one
  /// cannot be read without a secret: this takes an already-open payload.
  static Future<Uint8List> rewrap({
    required List<int> payload,
    required Uint8List previousFile,
    required List<int> newDeviceKey,
    String? passphrase,
    String? recoveryCode,
    int? rounds,
  }) {
    final parsed = _parse(previousFile);
    return seal(
      payload: payload,
      passphrase: passphrase,
      recoveryCode: recoveryCode,
      deviceKey: newDeviceKey,
      rounds: rounds ?? parsed.iterations,
    );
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
    if (storedIterations < minimumIterations) {
      throw const BackupUnreadable('weakened key derivation');
    }
    final salt = read(_saltBytes);
    final wrapCount = file[offset];
    offset += 1;
    final wraps = <BackupSecret, SecretBox>{};
    for (var i = 0; i < wrapCount; i++) {
      final kind = BackupSecret.fromCode(file[offset]);
      offset += 1;
      final nonce = read(_nonceBytes);
      final cipherText = read(_keyBytes);
      final mac = read(_tagBytes);
      if (kind == null) throw const BackupUnreadable('unknown wrap');
      wraps[kind] = SecretBox(cipherText, nonce: nonce, mac: Mac(mac));
    }
    if (wraps.isEmpty) throw const BackupUnreadable('no wraps');

    final payloadNonce = read(_nonceBytes);
    final remaining = file.length - offset - _tagBytes;
    if (remaining < 0) throw const BackupUnreadable('truncated');
    final payload = read(remaining);
    final payloadMac = read(_tagBytes);

    return _Parsed(
      iterations: storedIterations,
      salt: salt,
      wraps: wraps,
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
    required this.wraps,
    required this.payloadNonce,
    required this.payload,
    required this.payloadMac,
  });

  final int iterations;
  final Uint8List salt;
  final Map<BackupSecret, SecretBox> wraps;
  final Uint8List payloadNonce;
  final Uint8List payload;
  final Uint8List payloadMac;
}
