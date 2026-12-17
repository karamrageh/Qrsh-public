import 'package:flutter_test/flutter_test.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:qrsh/features/backup/data/google_backup_account.dart';
import 'package:qrsh/features/backup/data/google_identity.dart';
import 'package:qrsh/features/backup/domain/backup_account.dart';

class _Identity implements GoogleIdentityGateway {
  String? email;
  bool refuse = false;
  bool headersNull = false;
  bool throwOnSilent = false;
  List<String>? askedScopes;
  int authenticateCalls = 0;
  int signOutCalls = 0;

  @override
  Future<String?> silentEmail() async {
    if (throwOnSilent) {
      throw GoogleSignInException(
        code: GoogleSignInExceptionCode.canceled,
        description: 'nobody',
      );
    }
    return email;
  }

  @override
  Future<String> authenticate() async {
    authenticateCalls++;
    if (refuse) {
      throw GoogleSignInException(
        code: GoogleSignInExceptionCode.canceled,
        description: 'backed out',
      );
    }
    email = 'him@example.com';
    return email!;
  }

  @override
  Future<void> signOut() async {
    signOutCalls++;
    email = null;
  }

  @override
  Future<Map<String, String>?> headers(List<String> scopes) async {
    askedScopes = scopes;
    if (headersNull) return null;
    return {'Authorization': 'Bearer token'};
  }
}

void main() {
  late _Identity identity;
  late GoogleBackupAccount account;

  setUp(() {
    identity = _Identity();
    account = GoogleBackupAccount(identity: identity);
  });

  test('a silent check reports the account or nobody', () async {
    expect(await account.currentEmail(), isNull);

    identity.email = 'him@example.com';
    expect(await account.currentEmail(), 'him@example.com');
  });

  test('a cancelled silent check is nobody signed in, not a failure', () async {
    identity.throwOnSilent = true;

    expect(await account.currentEmail(), isNull);
  });

  test('signing in returns the account that signed in', () async {
    expect(await account.signIn(), 'him@example.com');
    expect(identity.authenticateCalls, 1);
  });

  test('backing out of the picker is refused, not an error', () async {
    identity.refuse = true;

    await expectLater(account.signIn(), throwsA(isA<BackupAccountRefused>()));
  });

  test('signing out forgets the account on this phone', () async {
    await account.signOut();

    expect(identity.signOutCalls, 1);
  });

  test('authorization asks for the app-data scope and nothing else', () async {
    await account.authorizationHeaders();

    expect(identity.askedScopes, [GoogleBackupAccount.appDataScope]);
  });

  test('no token without the person means a sign-in is needed', () async {
    identity.headersNull = true;

    await expectLater(
      account.authorizationHeaders(),
      throwsA(isA<BackupAccountNeedsSignIn>()),
    );
  });
}
