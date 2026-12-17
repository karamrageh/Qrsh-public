import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

// Private fields with named parameters: Dart does not allow an initializing
// formal to start with an underscore.
// ignore_for_file: prefer_initializing_formals

import 'package:http/http.dart' as http;

import '../domain/backup_account.dart';
import '../domain/backup_destination.dart';

/// The app's own private folder in the account's Drive.
///
/// The folder is the app-data folder: it is not visible in the person's Drive,
/// no file browser can open it, and no other app can read it. It is reachable
/// only by an authorized call from this app, which is what makes it the right
/// place for a copy that must survive a lost phone without asking the person to
/// remember anything.
///
/// Everything here goes through [BackupAccount] for authorization, so a token
/// that needs refreshing is the account's business and not this class's.
class DriveDestination implements BackupDestination {
  /// The longest a single Drive call may take. Nothing on the backup screen is
  /// allowed to wait forever: a spinner that never stops cannot even be
  /// reported as a problem.
  static const Duration deadline = Duration(seconds: 20);

  DriveDestination({
    required http.Client client,
    required BackupAccount account,
  }) : _client = client,
       _account = account;

  static const String _api = 'www.googleapis.com';
  static const String _appData = 'appDataFolder';

  final http.Client _client;
  final BackupAccount _account;

  @override
  Future<RemoteCopy?> describe(String name) async {
    final files = await _list(name);
    if (files.isEmpty) return null;
    final file = files.first;
    return RemoteCopy(
      name: name,
      modifiedAt: DateTime.tryParse('${file['modifiedTime'] ?? ''}'),
      sizeBytes: int.tryParse('${file['size'] ?? ''}'),
    );
  }

  @override
  Future<Uint8List?> get(String name) async {
    final files = await _list(name);
    if (files.isEmpty) return null;
    final id = files.first['id'];
    if (id == null) return null;
    final response = await _send(
      'GET',
      Uri.https(_api, '/drive/v3/files/$id', {'alt': 'media'}),
    );
    if (response.statusCode == 404) return null;
    _requireOk(response, 'read $name');
    return response.bodyBytes;
  }

  @override
  Future<void> put(String name, Uint8List bytes) async {
    final files = await _list(name);
    if (files.isEmpty) {
      await _create(name, bytes);
      return;
    }
    final id = files.first['id'];
    if (id == null) throw const BackupDestinationUnavailable('copy has no id');
    final response = await _send(
      'PATCH',
      Uri.https(_api, '/upload/drive/v3/files/$id', {'uploadType': 'media'}),
      body: bytes,
      contentType: 'application/octet-stream',
    );
    _requireOk(response, 'write $name');
  }

  /// The files in the app's folder with this name. Drive allows the same name
  /// twice, so this asks for the newest one rather than assuming there is one.
  Future<List<Map<String, Object?>>> _list(String name) async {
    final response = await _send(
      'GET',
      Uri.https(_api, '/drive/v3/files', {
        'spaces': 'appData',
        'q': "name = '$name' and trashed = false",
        'orderBy': 'modifiedTime desc',
        'pageSize': '1',
        'fields': 'files(id,name,size,modifiedTime)',
      }),
    );
    _requireOk(response, 'look for $name');
    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (decoded is! Map<String, Object?>) {
      throw const BackupDestinationUnavailable('unexpected answer from Drive');
    }
    final files = decoded['files'];
    if (files is! List) return const [];
    return files.whereType<Map<String, Object?>>().toList();
  }

  Future<void> _create(String name, Uint8List bytes) async {
    final metadata = jsonEncode({
      'name': name,
      'parents': [_appData],
    });
    final boundary = 'qrsh-${DateTime.now().microsecondsSinceEpoch}';
    final body = BytesBuilder(copy: false)
      ..add(utf8.encode('--$boundary\r\n'))
      ..add(
        utf8.encode(
          'Content-Type: application/json; charset=UTF-8\r\n\r\n$metadata\r\n',
        ),
      )
      ..add(utf8.encode('--$boundary\r\n'))
      ..add(utf8.encode('Content-Type: application/octet-stream\r\n\r\n'))
      ..add(bytes)
      ..add(utf8.encode('\r\n--$boundary--'));
    final response = await _send(
      'POST',
      Uri.https(_api, '/upload/drive/v3/files', {'uploadType': 'multipart'}),
      body: body.toBytes(),
      contentType: 'multipart/related; boundary=$boundary',
    );
    _requireOk(response, 'create $name');
  }

  Future<http.Response> _send(
    String method,
    Uri url, {
    Uint8List? body,
    String? contentType,
  }) async {
    Map<String, String> headers;
    try {
      headers = await _account.authorizationHeaders();
    } on BackupAccountNeedsSignIn {
      rethrow;
    } on Object catch (error) {
      throw BackupDestinationUnavailable('no authorization: $error');
    }
    if (contentType != null) headers['Content-Type'] = contentType;
    final request = http.Request(method, url)..headers.addAll(headers);
    if (body != null) request.bodyBytes = body;
    try {
      final streamed = await _client.send(request).timeout(deadline);
      return await http.Response.fromStream(streamed).timeout(deadline);
    } on TimeoutException {
      throw const BackupDestinationUnavailable('Drive did not answer');
    } on Object catch (error) {
      throw BackupDestinationUnavailable('Drive unreachable: $error');
    }
  }

  void _requireOk(http.Response response, String what) {
    if (response.statusCode >= 200 && response.statusCode < 300) return;
    if (response.statusCode == 401 || response.statusCode == 403) {
      throw const BackupAccountNeedsSignIn('Drive refused the token');
    }
    throw BackupDestinationUnavailable(
      'could not $what: ${response.statusCode}',
    );
  }
}
