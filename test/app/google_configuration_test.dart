import 'package:flutter_test/flutter_test.dart';
import 'package:qrsh/features/backup/data/google_configuration.dart';

void main() {
  test('a build with both clients passes', () {
    expect(
      () => assertGoogleConfiguration(
        androidClientId: 'android.apps.googleusercontent.com',
        serverClientId: 'web.apps.googleusercontent.com',
      ),
      returnsNormally,
    );
  });

  test('a missing Android client fails and names it', () {
    expect(
      () => assertGoogleConfiguration(
        androidClientId: '',
        serverClientId: 'web.apps.googleusercontent.com',
      ),
      throwsA(
        isA<StateError>().having(
          (error) => error.message,
          'message',
          contains('QRSH_GOOGLE_CLIENT_ID'),
        ),
      ),
    );
  });

  test('a missing Web client fails and says Android needs it', () {
    expect(
      () => assertGoogleConfiguration(
        androidClientId: 'android.apps.googleusercontent.com',
        serverClientId: '   ',
      ),
      throwsA(
        isA<StateError>().having(
          (error) => error.message,
          'message',
          contains('QRSH_GOOGLE_SERVER_CLIENT_ID'),
        ),
      ),
    );
  });

  test('both missing are both named in one message', () {
    expect(
      () => assertGoogleConfiguration(androidClientId: '', serverClientId: ''),
      throwsA(
        isA<StateError>().having(
          (error) => error.message,
          'message',
          allOf(
            contains('QRSH_GOOGLE_CLIENT_ID'),
            contains('QRSH_GOOGLE_SERVER_CLIENT_ID'),
          ),
        ),
      ),
    );
  });
}
