import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:qrsh/features/backup/domain/backup_envelope.dart';

void main() {
  final payload = Uint8List.fromList(utf8.encode('{"netWorth":13874950}'));
  final deviceKey = Uint8List.fromList(List.generate(32, (i) => i + 1));

  test('a file with all three wraps opens with any one of them', () async {
    final file = await BackupEnvelope.seal(
      payload: payload,
      passphrase: 'his passphrase',
      recoveryCode: 'ABCD-EFGH-JKMN-PQRS-TUVW-XYZ2-3456-7890',
      deviceKey: deviceKey,
      rounds: 100000,
    );

    expect(
      await BackupEnvelope.openWithPassphrase(
        file: file,
        passphrase: 'his passphrase',
      ),
      payload,
    );
    expect(
      await BackupEnvelope.openWithRecoveryCode(
        file: file,
        recoveryCode: 'ABCD-EFGH-JKMN-PQRS-TUVW-XYZ2-3456-7890',
      ),
      payload,
    );
    expect(
      await BackupEnvelope.openWithDeviceKey(file: file, deviceKey: deviceKey),
      payload,
    );
  });

  test('the header says which secrets are present', () async {
    final passphraseOnly = await BackupEnvelope.seal(
      payload: payload,
      passphrase: 'p',
      rounds: 100000,
    );
    expect(BackupEnvelope.availableSecrets(passphraseOnly), {
      BackupSecret.passphrase,
    });

    final deviceOnly = await BackupEnvelope.seal(
      payload: payload,
      deviceKey: deviceKey,
      rounds: 100000,
    );
    expect(BackupEnvelope.availableSecrets(deviceOnly), {
      BackupSecret.deviceKey,
    });
    // A phone-only backup does not pretend a passphrase will open it.
    expect(
      () => BackupEnvelope.openWithPassphrase(
        file: deviceOnly,
        passphrase: 'anything',
      ),
      throwsA(isA<BackupUnreadable>()),
    );
  });

  test('a backup with no secret at all is refused', () async {
    expect(
      () => BackupEnvelope.seal(payload: payload),
      throwsA(isA<ArgumentError>()),
    );
  });

  test(
    'a keystore key that has been replaced does not open the old file',
    () async {
      final file = await BackupEnvelope.seal(
        payload: payload,
        passphrase: 'his passphrase',
        deviceKey: deviceKey,
        rounds: 100000,
      );
      final newDeviceKey = Uint8List.fromList(
        List.generate(32, (i) => 255 - i),
      );

      expect(
        () => BackupEnvelope.openWithDeviceKey(
          file: file,
          deviceKey: newDeviceKey,
        ),
        throwsA(isA<BackupUnreadable>()),
      );
      // The passphrase still does: an invalidated keystore costs the automatic
      // path, never his access.
      expect(
        await BackupEnvelope.openWithPassphrase(
          file: file,
          passphrase: 'his passphrase',
        ),
        payload,
      );
    },
  );

  test(
    'rewrapping after a keystore invalidation keeps the other secrets',
    () async {
      final file = await BackupEnvelope.seal(
        payload: payload,
        passphrase: 'his passphrase',
        recoveryCode: 'ABCD-EFGH-JKMN-PQRS-TUVW-XYZ2-3456-7890',
        deviceKey: deviceKey,
        rounds: 100000,
      );
      final newDeviceKey = Uint8List.fromList(
        List.generate(32, (i) => 255 - i),
      );

      final rewritten = await BackupEnvelope.rewrap(
        payload: payload,
        previousFile: file,
        newDeviceKey: newDeviceKey,
        passphrase: 'his passphrase',
        recoveryCode: 'ABCD-EFGH-JKMN-PQRS-TUVW-XYZ2-3456-7890',
      );

      expect(
        await BackupEnvelope.openWithDeviceKey(
          file: rewritten,
          deviceKey: newDeviceKey,
        ),
        payload,
      );
      expect(
        await BackupEnvelope.openWithPassphrase(
          file: rewritten,
          passphrase: 'his passphrase',
        ),
        payload,
      );
      expect(
        await BackupEnvelope.openWithRecoveryCode(
          file: rewritten,
          recoveryCode: 'ABCD-EFGH-JKMN-PQRS-TUVW-XYZ2-3456-7890',
        ),
        payload,
      );
    },
  );
}
