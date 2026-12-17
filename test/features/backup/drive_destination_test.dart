import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:qrsh/features/backup/data/drive_destination.dart';
import 'package:qrsh/features/backup/domain/backup_account.dart';
import 'package:qrsh/features/backup/domain/backup_destination.dart';

class _Account implements BackupAccount {
  bool needsSignIn = false;
  int headerCalls = 0;

  @override
  Future<String?> currentEmail() async => 'him@example.com';

  @override
  Future<String> signIn() async => 'him@example.com';

  @override
  Future<void> signOut() async {}

  @override
  Future<Map<String, String>> authorizationHeaders() async {
    headerCalls++;
    if (needsSignIn) throw const BackupAccountNeedsSignIn('expired');
    return {'Authorization': 'Bearer test-token'};
  }
}

void main() {
  late _Account account;
  final bytes = Uint8List.fromList(List<int>.generate(64, (i) => i));

  setUp(() => account = _Account());

  test('a copy that is not there yet is null, not an error', () async {
    final client = MockClient((request) async {
      expect(request.url.queryParameters['spaces'], 'appData');
      expect(request.url.queryParameters['q'], contains("name = 'copy'"));
      return http.Response('{"files":[]}', 200);
    });
    final destination = DriveDestination(client: client, account: account);

    expect(await destination.describe('copy'), isNull);
    expect(await destination.get('copy'), isNull);
  });

  test('a copy that is there comes back with its time and size', () async {
    final client = MockClient((request) async {
      return http.Response(
        '{"files":[{"id":"abc","name":"copy","size":"4096",'
        '"modifiedTime":"2026-12-17T07:30:00.000Z"}]}',
        200,
      );
    });
    final destination = DriveDestination(client: client, account: account);

    final copy = await destination.describe('copy');

    expect(copy?.name, 'copy');
    expect(copy?.sizeBytes, 4096);
    expect(copy?.modifiedAt, DateTime.utc(2026, 12, 17, 7, 30));
  });

  test('reading a copy asks for its bytes, with the account token', () async {
    final client = MockClient((request) async {
      if (request.url.queryParameters['alt'] == 'media') {
        expect(request.headers['Authorization'], 'Bearer test-token');
        return http.Response.bytes(bytes, 200);
      }
      return http.Response('{"files":[{"id":"abc"}]}', 200);
    });
    final destination = DriveDestination(client: client, account: account);

    expect(await destination.get('copy'), bytes);
  });

  test('writing a new copy creates it in the app-data folder', () async {
    late http.Request sent;
    final client = MockClient((request) async {
      if (request.method == 'GET') return http.Response('{"files":[]}', 200);
      sent = request;
      return http.Response('{"id":"new"}', 200);
    });
    final destination = DriveDestination(client: client, account: account);

    await destination.put('copy', bytes);

    expect(sent.method, 'POST');
    expect(sent.url.queryParameters['uploadType'], 'multipart');
    expect(sent.headers['Content-Type'], startsWith('multipart/related'));
    final body = utf8.decode(sent.bodyBytes, allowMalformed: true);
    expect(body, contains('"parents":["appDataFolder"]'));
    expect(body, contains('"name":"copy"'));
    expect(sent.bodyBytes.length, greaterThan(bytes.length));
  });

  test('writing over an existing copy updates it in place', () async {
    late http.Request sent;
    final client = MockClient((request) async {
      if (request.method == 'GET') {
        return http.Response('{"files":[{"id":"abc"}]}', 200);
      }
      sent = request;
      return http.Response('{}', 200);
    });
    final destination = DriveDestination(client: client, account: account);

    await destination.put('copy', bytes);

    expect(sent.method, 'PATCH');
    expect(sent.url.path, contains('/files/abc'));
    expect(sent.url.queryParameters['uploadType'], 'media');
    expect(sent.bodyBytes, bytes);
  });

  test('a refused token is a sign-in, not a dead end', () async {
    final client = MockClient((request) async => http.Response('{}', 401));
    final destination = DriveDestination(client: client, account: account);

    await expectLater(
      destination.get('copy'),
      throwsA(isA<BackupAccountNeedsSignIn>()),
    );
  });

  test('a broken connection is a reason the screen can show', () async {
    final client = MockClient((request) async => throw Exception('no network'));
    final destination = DriveDestination(client: client, account: account);

    await expectLater(
      destination.get('copy'),
      throwsA(isA<BackupDestinationUnavailable>()),
    );
  });

  test('a server error is a reason, and says which call failed', () async {
    final client = MockClient((request) async => http.Response('nope', 500));
    final destination = DriveDestination(client: client, account: account);

    await expectLater(
      destination.get('copy'),
      throwsA(
        isA<BackupDestinationUnavailable>().having(
          (error) => error.reason,
          'reason',
          contains('look for copy'),
        ),
      ),
    );
  });
}
