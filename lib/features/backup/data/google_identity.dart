import 'package:google_sign_in/google_sign_in.dart';

/// The three things the app asks Google for, behind one seam.
///
/// The plugin is a singleton with a platform channel behind it, so the account
/// that uses it is tested against this interface instead: the sign-in logic is
/// worth testing, and a test cannot press a Google account picker.
abstract interface class GoogleIdentityGateway {
  /// Who is signed in, without showing anything. Null when nobody is.
  Future<String?> silentEmail();

  /// Shows the account picker. Returns the email that signed in.
  Future<String> authenticate();

  Future<void> signOut();

  /// Authorization headers for [scopes], refreshing silently. Null when the
  /// person has to be present.
  Future<Map<String, String>?> headers(List<String> scopes);
}

/// The real one: google_sign_in, initialized once for the process.
class GoogleIdentityPlugin implements GoogleIdentityGateway {
  GoogleIdentityPlugin._(this._signIn);

  final GoogleSignIn _signIn;
  GoogleSignInAccount? _account;

  /// Initializes the plugin. [clientId] is the Android OAuth client the app was
  /// registered under; when it is empty the platform matches the app by package
  /// name and signing certificate instead, which is the normal Android case.
  static Future<GoogleIdentityPlugin> create({String? clientId}) async {
    final signIn = GoogleSignIn.instance;
    await signIn.initialize(
      clientId: (clientId == null || clientId.isEmpty) ? null : clientId,
    );
    return GoogleIdentityPlugin._(signIn);
  }

  @override
  Future<String?> silentEmail() async {
    final account =
        _account ?? await _signIn.attemptLightweightAuthentication();
    _account = account;
    return account?.email;
  }

  @override
  Future<String> authenticate() async {
    final account = await _signIn.authenticate();
    _account = account;
    return account.email;
  }

  @override
  Future<void> signOut() async {
    await _signIn.signOut();
    _account = null;
  }

  @override
  Future<Map<String, String>?> headers(List<String> scopes) async {
    final account =
        _account ?? await _signIn.attemptLightweightAuthentication();
    if (account == null) return null;
    _account = account;
    return account.authorizationClient.authorizationHeaders(scopes);
  }
}
