import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:qrsh/features/backup/data/google_oauth.dart';
import 'package:qrsh/generated/build_config.dart';

import '../../../tool/generate_build_config.dart' as generator;

void main() {
  group('the build configuration', () {
    test('the app reads its client IDs from the generated file', () {
      // One source. A define that does not arrive leaves an empty string, which
      // is how this app shipped a build that could not sign in.
      expect(googleOAuthClientId, BuildConfig.googleClientId);
      expect(googleOAuthServerClientId, BuildConfig.googleServerClientId);
    });

    test('the checked-in file is exactly what the generator writes for nothing', () {
      // If these drift, a build that forgot to run the generator looks the same
      // as one that ran it, and the only symptom is a refusal on the phone.
      final checkedIn = File('lib/generated/build_config.dart')
          .readAsStringSync();
      expect(
        generator.buildConfigSource(androidClientId: '', serverClientId: ''),
        checkedIn,
        reason: 'lib/generated/build_config.dart was edited by hand',
      );
    });

    test(
      'the generator writes both values where the compiler will read them',
      () {
        final source = generator.buildConfigSource(
          androidClientId: 'android.apps.googleusercontent.com',
          serverClientId: 'server.apps.googleusercontent.com',
        );
        expect(
          source,
          contains("googleClientId = 'android.apps.googleusercontent.com'"),
        );
        expect(
          source,
          contains(
            "googleServerClientId = 'server.apps.googleusercontent.com'",
          ),
        );
      },
    );

    test('a value cannot write code into the build', () {
      final source = generator.buildConfigSource(
        androidClientId: r"a' ; evil(); //",
        serverClientId: r'$secret',
      );
      expect(source, contains(r"googleClientId = 'a\' ; evil(); //'"));
      expect(source, contains(r"googleServerClientId = '\$secret'"));
    });

    test(
      'the generator refuses to write a configuration that cannot sign in',
      () {
        final result = Process.runSync(
          'dart',
          [
            'run',
            'tool/generate_build_config.dart',
            '/tmp/qrsh-empty-config-check.dart',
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
        expect(File('/tmp/qrsh-empty-config-check.dart').existsSync(), isFalse);
      },
    );
  });
}
