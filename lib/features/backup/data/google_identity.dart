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

  /// The longest the plugin may take to set itself up. Initialization talks to
  /// the platform, and a platform that does not answer must not hold the app's
  /// first screen: this is the call that left the backup screen spinning with
  /// no deadline behind it.
  static const Duration initDeadline = Duration(seconds: 10);

  /// The longest a silent check or a token refresh may take. Neither shows
  /// anything to the person, so neither may hang: past this they are "no
  /// answer", which the screen can say.
  static const Duration quietDeadline = Duration(seconds: 10);

  static Future<GoogleIdentityPlugin>? _creating;

  final GoogleSignIn _signIn;
  GoogleSignInAccount? _account;

  /// Initializes the plugin once for the process.
  ///
  /// Calling initialize twice on the plugin's singleton is not safe, and a
  /// provider can be built more than once, so the first call's future is kept
  /// and shared. A failed attempt is forgotten so a retry can try again.
  static Future<GoogleIdentityPlugin> create({
    String? clientId,
    String? serverClientId,
    Duration deadline = initDeadline,
  }) {
    final existing = _creating;
    if (existing != null) return existing;
    final created = _initialize(clientId: clientId, deadline: deadline)
        .catchError((Object error) {
          _creating = null;
          throw error;
        });
    _creating = created;
    return created;
  }

  static Future<GoogleIdentityPlugin> _initialize({
    String? clientId,
    String? serverClientId,
    required Duration deadline,
  }) async {
    final signIn = GoogleSignIn.instance;
    await signIn
        .initialize(
          clientId: (clientId == null || clientId.isEmpty) ? null : clientId,
          // Android refuses to initialise without this one, and it must be the
          // Web client: the id token is issued to a server client.
          serverClientId: (serverClientId == null || serverClientId.isEmpty)
              ? null
              : serverClientId,
        )
        .timeout(deadline);
    return GoogleIdentityPlugin._(signIn);
  }

  @override
  Future<String?> silentEmail() async {
    final account = await _quietAccount();
    _account = account;
    return account?.email;
  }

  /// The account the platform already knows, without showing anything.
  ///
  /// The plugin answers with no future at all on a platform that cannot do this
  /// quietly, which is "nobody signed in" rather than an error, and the future
  /// it does give is held to [quietDeadline].
  Future<GoogleSignInAccount?> _quietAccount() async {
    final known = _account;
    if (known != null) return known;
    final attempt = _signIn.attemptLightweightAuthentication();
    if (attempt == null) return null;
    return attempt.timeout(quietDeadline);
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
    final account = await _quietAccount();
    if (account == null) return null;
    _account = account;
    return account.authorizationClient
        .authorizationHeaders(scopes)
        .timeout(quietDeadline);
  }
}
