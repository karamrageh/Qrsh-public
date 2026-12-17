import 'package:google_sign_in/google_sign_in.dart';

// Private field with a named parameter: Dart does not allow an initializing
// formal to start with an underscore.
// ignore_for_file: prefer_initializing_formals

import '../domain/backup_account.dart';
import 'google_identity.dart';

/// The Google account a copy belongs to.
///
/// One scope and one scope only: the app-data folder. It grants nothing in the
/// person's own Drive, cannot see their files, and does not appear in their
/// Drive at all. Asking for more than the copy needs would be the kind of
/// permission a person is right to refuse.
class GoogleBackupAccount implements BackupAccount {
  GoogleBackupAccount({required GoogleIdentityGateway identity})
    : _identity = identity;

  static const String appDataScope =
      'https://www.googleapis.com/auth/drive.appdata';

  static const List<String> scopes = [appDataScope];

  final GoogleIdentityGateway _identity;

  @override
  Future<String?> currentEmail() async {
    try {
      return await _identity.silentEmail();
    } on GoogleSignInException catch (error) {
      // A cancelled or unavailable silent attempt means "nobody is signed in",
      // not "something broke": the screen should offer the button, not a card
      // about a failure the person never caused.
      if (error.code == GoogleSignInExceptionCode.canceled) return null;
      rethrow;
    }
  }

  @override
  Future<String> signIn() async {
    try {
      return await _identity.authenticate();
    } on GoogleSignInException catch (error) {
      throw BackupAccountRefused(
        '${error.code.name}: ${error.description ?? ''}',
        kind: refusalFor(error),
      );
    }
  }

  /// Which of the three problems a sign-in failure is.
  ///
  /// The plugin has no code for "no network" or "not on the test list", so the
  /// answer comes from its code and its own words. It is a pure function of the
  /// exception on purpose: the screen's message is only as good as this, and a
  /// wrong message here sends him looking in the wrong place.
  static SignInRefusal refusalFor(GoogleSignInException error) {
    if (error.code == GoogleSignInExceptionCode.canceled) {
      return SignInRefusal.canceled;
    }
    final text = '${error.code.name} ${error.description ?? ''}'.toLowerCase();
    if (text.contains('network') ||
        text.contains('timeout') ||
        text.contains('timed out') ||
        text.contains('connection') ||
        text.contains('unreachable') ||
        text.contains('offline')) {
      return SignInRefusal.noNetwork;
    }
    if (text.contains('access_denied') ||
        text.contains('accessdenied') ||
        text.contains('access blocked') ||
        text.contains('accessblocked') ||
        text.contains('not allowed') ||
        text.contains('unauthorized') ||
        text.contains('test user') ||
        text.contains('403') ||
        text.contains('invalid_client') ||
        text.contains('unregistered')) {
      return SignInRefusal.notAllowed;
    }
    return SignInRefusal.refused;
  }

  @override
  Future<void> signOut() => _identity.signOut();

  @override
  Future<Map<String, String>> authorizationHeaders() async {
    final headers = await _identity.headers(scopes);
    if (headers == null) {
      throw const BackupAccountNeedsSignIn('no token without the person');
    }
    return headers;
  }
}
