import 'dart:io';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qrsh/features/backup/data/build_config.dart';

import '../../../tool/generate_build_config.dart' as generator;

/// An asset bundle that answers with one string, or refuses like a missing
/// asset does.
class _Bundle extends AssetBundle {
  _Bundle(this.raw);

  final String? raw;

  @override
  Future<ByteData> load(String key) async {
    throw FlutterError('not needed by this test: $key');
  }

  @override
  Future<String> loadString(String key, {bool cache = true}) async {
    final value = raw;
    if (value == null) throw FlutterError('Unable to load asset: $key');
    return value;
  }
}

void main() {
  group('the build configuration', () {
    test('both values make a configured build', () async {
      final config = await BuildConfig.load(
        bundle: _Bundle(
          '{"googleClientId":"a.apps.googleusercontent.com",'
          '"googleServerClientId":"s.apps.googleusercontent.com"}',
        ),
      );
      expect(config.isConfigured, isTrue);
      expect(config.googleClientId, 'a.apps.googleusercontent.com');
      expect(config.googleServerClientId, 's.apps.googleusercontent.com');
    });

    test('a packaged but empty configuration is not configured', () async {
      final config = await BuildConfig.load(
        bundle: _Bundle('{"googleClientId":"","googleServerClientId":""}'),
      );
      expect(config.isConfigured, isFalse);
    });

    test('a missing asset is an unconfigured build, not a crash', () async {
      final config = await BuildConfig.load(bundle: _Bundle(null));
      expect(config.isConfigured, isFalse);
      expect(config.googleClientId, '');
    });

    test('a malformed or incomplete file is an unconfigured build', () {
      expect(BuildConfig.fromJson('not json').isConfigured, isFalse);
      expect(BuildConfig.fromJson('[]').isConfigured, isFalse);
      expect(BuildConfig.fromJson('{}').isConfigured, isFalse);
      expect(
        BuildConfig.fromJson('{"googleClientId":5,"googleServerClientId":6}')
            .isConfigured,
        isFalse,
      );
      // One of the two is not enough: Android refuses without the server
      // client, and the Android client names the app.
      expect(
        BuildConfig.fromJson('{"googleClientId":"a","googleServerClientId":""}')
            .isConfigured,
        isFalse,
      );
    });

    test('surrounding whitespace is not a value', () {
      final config = BuildConfig.fromJson(
        '{"googleClientId":"  ","googleServerClientId":" s "}',
      );
      expect(config.isConfigured, isFalse);
      expect(config.googleServerClientId, 's');
    });

    test('the checked-in file is exactly what the generator writes', () {
      // If these drift, a build that forgot to run the generator looks the same
      // as one that ran it, and the only symptom is a refusal on the phone.
      final checkedIn = File(BuildConfig.assetPath).readAsStringSync();
      expect(
        generator.buildConfigJson(androidClientId: '', serverClientId: ''),
        checkedIn,
        reason: '${BuildConfig.assetPath} was edited by hand',
      );
    });

    test('the generator writes both values into the file the app reads', () {
      final json = generator.buildConfigJson(
        androidClientId: 'android.apps.googleusercontent.com',
        serverClientId: 'server.apps.googleusercontent.com',
      );
      final config = BuildConfig.fromJson(json);
      expect(config.googleClientId, 'android.apps.googleusercontent.com');
      expect(config.googleServerClientId, 'server.apps.googleusercontent.com');
      expect(config.isConfigured, isTrue);
    });

    test(
      'the generator refuses to write a configuration that cannot sign in',
      () {
        final result = Process.runSync(
          'dart',
          [
            'run',
            'tool/generate_build_config.dart',
            '/tmp/qrsh-empty-config-check.json',
          ],
          environment: {
            'QRSH_GOOGLE_CLIENT_ID': '',
            'QRSH_GOOGLE_SERVER_CLIENT_ID': '',
            'PATH': Platform.environment['PATH'] ?? '',
            'PUB_CACHE': Platform.environment['PUB_CACHE'] ?? '',
            'HOME': Platform.environment['HOME'] ?? '',
          },
        );
        expect(result.exitCode, isNot(0));
        expect(result.stderr.toString(), contains('cannot sign in'));
        expect(File('/tmp/qrsh-empty-config-check.json').existsSync(), isFalse);
      },
    );
  });
}
