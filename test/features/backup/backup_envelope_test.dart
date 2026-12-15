import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:qrsh/features/backup/domain/backup_envelope.dart';

void main() {
  const passphrase = 'the-long-way-home-2026';
  const recovery = 'ABCD-EFGH-JKLM-NPQR-STUV-WXYZ-2345-6789';
  final payload = Uint8List.fromList(
    utf8.encode('{"accounts":[{"id":"a1","balance":10343000}]}'),
  );

  test(
    'a backup opens with the passphrase and comes back byte for byte',
    () async {
      final file = await BackupEnvelope.seal(
        payload: payload,
        passphrase: passphrase,
        recoveryCode: recovery,
      );

      final opened = await BackupEnvelope.openWithPassphrase(
        file: file,
        passphrase: passphrase,
      );

      expect(opened, payload);
      expect(BackupEnvelope.looksLikeBackup(file), isTrue);
    },
  );

  test('the recovery code opens the same backup', () async {
    final file = await BackupEnvelope.seal(
      payload: payload,
      passphrase: passphrase,
      recoveryCode: recovery,
      rounds: 100000,
    );

    final opened = await BackupEnvelope.openWithRecoveryCode(
      file: file,
      recoveryCode: recovery,
    );

    expect(opened, payload);
  });

  test('the recovery code is read the way a person types it back', () async {
    final file = await BackupEnvelope.seal(
      payload: payload,
      passphrase: passphrase,
      recoveryCode: recovery,
      rounds: 100000,
    );

    final opened = await BackupEnvelope.openWithRecoveryCode(
      file: file,
      recoveryCode: 'abcdefghjklmnpqrstuvwxyz23456789',
    );

    expect(opened, payload);
  });

  test('a wrong passphrase opens nothing', () async {
    final file = await BackupEnvelope.seal(
      payload: payload,
      passphrase: passphrase,
      recoveryCode: recovery,
      rounds: 100000,
    );

    expect(
      () => BackupEnvelope.openWithPassphrase(
        file: file,
        passphrase: 'not-the-passphrase',
      ),
      throwsA(isA<BackupUnreadable>()),
    );
  });

  test('an altered byte opens nothing', () async {
    final file = await BackupEnvelope.seal(
      payload: payload,
      passphrase: passphrase,
      recoveryCode: recovery,
      rounds: 100000,
    );
    final altered = Uint8List.fromList(file);
    altered[altered.length - 40] = altered[altered.length - 40] ^ 0xFF;

    expect(
      () => BackupEnvelope.openWithPassphrase(
        file: altered,
        passphrase: passphrase,
      ),
      throwsA(isA<BackupUnreadable>()),
    );
  });

  test('the payload is not readable in the file', () async {
    final file = await BackupEnvelope.seal(
      payload: payload,
      passphrase: passphrase,
      recoveryCode: recovery,
      rounds: 100000,
    );

    final asText = latin1.decode(file, allowInvalid: true);
    expect(asText.contains('accounts'), isFalse);
    expect(asText.contains('10343000'), isFalse);
  });

  test('two backups of the same data differ', () async {
    final a = await BackupEnvelope.seal(
      payload: payload,
      passphrase: passphrase,
      recoveryCode: recovery,
      rounds: 100000,
    );
    final b = await BackupEnvelope.seal(
      payload: payload,
      passphrase: passphrase,
      recoveryCode: recovery,
      rounds: 100000,
    );

    expect(a, isNot(b));
  });

  test('something that is not a backup is rejected before any secret', () {
    final notABackup = Uint8List.fromList(utf8.encode('hello world'));

    expect(BackupEnvelope.looksLikeBackup(notABackup), isFalse);
    expect(
      () => BackupEnvelope.openWithPassphrase(
        file: notABackup,
        passphrase: passphrase,
      ),
      throwsA(isA<BackupUnreadable>()),
    );
  });

  test('a recovery code is 128 bits in eight readable groups', () {
    final code = BackupEnvelope.generateRecoveryCode();
    final groups = code.split('-');

    expect(groups.length, 8);
    for (final group in groups) {
      expect(group.length, 4);
      // No characters that are easy to misread when copied off a screen.
      expect(RegExp(r'[01ILO]').hasMatch(group), isFalse);
    }
    expect(BackupEnvelope.generateRecoveryCode(), isNot(code));
  });
}
