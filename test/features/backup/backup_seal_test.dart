import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:qrsh/features/backup/domain/backup_seal.dart';

void main() {
  final key = Uint8List.fromList(List<int>.generate(32, (i) => i));
  final otherKey = Uint8List.fromList(List<int>.generate(32, (i) => 255 - i));
  final payload = Uint8List.fromList(List<int>.generate(4096, (i) => i % 251));

  test('a sealed payload opens under its own key', () async {
    final sealed = await BackupSeal.seal(payload: payload, key: key);

    expect(sealed.sublist(0, BackupSeal.magic.length), BackupSeal.magic);
    expect(sealed.length, greaterThan(payload.length));
    final opened = await BackupSeal.open(file: sealed, key: key);
    expect(opened, payload);
  });

  test('the same payload seals to different bytes every time', () async {
    final a = await BackupSeal.seal(payload: payload, key: key);
    final b = await BackupSeal.seal(payload: payload, key: key);

    // A fresh nonce per file: two copies that start the same would leak that
    // nothing changed between them, and reusing a nonce would break GCM.
    expect(a, isNot(b));
  });

  test('another key does not open it', () async {
    final sealed = await BackupSeal.seal(payload: payload, key: key);

    await expectLater(
      BackupSeal.open(file: sealed, key: otherKey),
      throwsA(isA<CopyUnreadable>()),
    );
  });

  test('one changed byte does not open it', () async {
    final sealed = await BackupSeal.seal(payload: payload, key: key);
    final tampered = Uint8List.fromList(sealed);
    tampered[tampered.length - 20] = tampered[tampered.length - 20] ^ 0x01;

    await expectLater(
      BackupSeal.open(file: tampered, key: key),
      throwsA(isA<CopyUnreadable>()),
    );
  });

  test('a file that is not a copy is refused before it is decrypted', () async {
    final rng = Random(7);
    final junk = Uint8List.fromList(
      List<int>.generate(200, (_) => rng.nextInt(256)),
    );

    await expectLater(
      BackupSeal.open(file: junk, key: key),
      throwsA(isA<CopyUnreadable>()),
    );
  });

  test('a cut-short copy is refused', () async {
    final sealed = await BackupSeal.seal(payload: payload, key: key);
    final short = Uint8List.sublistView(sealed, 0, sealed.length ~/ 2);

    await expectLater(
      BackupSeal.open(file: short, key: key),
      throwsA(isA<CopyUnreadable>()),
    );
  });

  test('a key that is not 32 bytes is a programming error, not a state', () {
    expect(() => BackupSeal.generateKey(Random(1)), returnsNormally);
    expect(
      () => BackupSeal.seal(payload: payload, key: [1, 2, 3]),
      throwsArgumentError,
    );
  });

  test('a generated key is 32 bytes and does not repeat', () {
    final a = BackupSeal.generateKey();
    final b = BackupSeal.generateKey();

    expect(a.length, BackupSeal.keyBytes);
    expect(a, isNot(b));
  });
}
