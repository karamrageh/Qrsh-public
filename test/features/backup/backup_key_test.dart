import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:qrsh/features/backup/domain/backup_key.dart';
import 'package:qrsh/features/backup/domain/backup_seal.dart';

void main() {
  final key = Uint8List.fromList(List<int>.generate(32, (i) => i * 3 % 256));

  test('a key survives the round trip through its file', () {
    final decoded = BackupKey.decode(BackupKey.encode(key));

    expect(decoded, key);
  });

  test('the key file names its version', () {
    final text = utf8.decode(BackupKey.encode(key));
    final json = jsonDecode(text) as Map<String, Object?>;

    expect(json['v'], BackupKey.version);
    expect(json['key'], isA<String>());
  });

  test('a file that is not a key is refused', () {
    final junk = Uint8List.fromList(utf8.encode('not a key at all'));

    expect(() => BackupKey.decode(junk), throwsA(isA<CopyUnreadable>()));
  });

  test('a key of the wrong length is refused', () {
    final short = Uint8List.fromList(
      utf8.encode(
        jsonEncode({
          'v': 1,
          'key': base64Encode([1, 2, 3]),
        }),
      ),
    );

    expect(() => BackupKey.decode(short), throwsA(isA<CopyUnreadable>()));
  });

  test('a key from a later format is refused rather than guessed at', () {
    final future = Uint8List.fromList(
      utf8.encode(
        jsonEncode({'v': BackupKey.version + 1, 'key': base64Encode(key)}),
      ),
    );

    expect(() => BackupKey.decode(future), throwsA(isA<CopyUnreadable>()));
  });

  test('encoding a key that is not 32 bytes is a programming error', () {
    expect(() => BackupKey.encode([1, 2, 3]), throwsArgumentError);
  });
}
