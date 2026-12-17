/// Who the copies belong to.
///
/// The account is the trust anchor of a copy: it is what makes a new phone able
/// to fetch the data back, and it is the only thing the user has to know. There
/// is no passphrase to remember and no code to keep, so this interface is
/// deliberately about one identity and nothing else.
abstract interface class BackupAccount {
  /// Who is signed in, without showing anything. Null when nobody is. This is
  /// what a scheduled backup asks before it writes, so it never opens a sign-in
  /// sheet with nobody looking at the screen.
  Future<String?> currentEmail();

  /// Signs in, showing the account picker if needed. Returns the email that
  /// signed in. Throws [BackupAccountRefused] when the person backs out, which
  /// is not an error to shout about.
  Future<String> signIn();

  /// Forgets the account on this phone. The copies stay where they are: they
  /// belong to the account, not to the phone.
  Future<void> signOut();

  /// The headers that authorize a request to the copy's storage, refreshing
  /// silently when the token has aged. Throws [BackupAccountNeedsSignIn] when
  /// nothing can be refreshed without the person present.
  Future<Map<String, String>> authorizationHeaders();
}

/// Why a sign-in did not happen. These are different problems with different
/// fixes, so the screen says which one it was instead of one grey message.
enum SignInRefusal {
  /// He closed the sheet. Nothing to report.
  canceled,

  /// There was no connection to Google.
  noNetwork,

  /// Google refused the account: it is not on the app's test-user list, or the
  /// permission was not granted.
  notAllowed,

  /// Google answered and would not sign him in for another reason.
  refused,
}

/// The person closed the sign-in sheet, or the account could not be reached.
class BackupAccountRefused implements Exception {
  const BackupAccountRefused(this.reason, {this.kind = SignInRefusal.refused});

  final String reason;
  final SignInRefusal kind;

  @override
  String toString() => 'BackupAccountRefused($reason, ${kind.name})';
}

/// The account needs the person present before it can authorize anything: a
/// token that cannot be refreshed silently, or a permission that was revoked.
class BackupAccountNeedsSignIn implements Exception {
  const BackupAccountNeedsSignIn(this.reason);
  final String reason;

  @override
  String toString() => 'BackupAccountNeedsSignIn($reason)';
}
