/// The two OAuth clients this app signs in with, and the one place they are
/// read.
///
/// Both are needed, for different reasons, and confusing them is a mistake that
/// only shows up on a device:
///
/// * [googleOAuthClientId] is the **Android** client. It names the app for the
///   Android platform, which identifies it by package name and signing
///   certificate. The Google plugin ignores this value at runtime on Android -
///   the registration is what matters - but it is the identity a web build and
///   the console agree on.
///
/// * [googleOAuthServerClientId] is the **Web** client. google_sign_in on
///   Android refuses to initialise without it, because the id token it can
///   return is issued to a server client. This one is required, not optional.
///
/// Values come from the build, never from source:
///
///     flutter build apk --dart-define-from-file=.env
///
/// with both names in `.env` (see `env.example`). An OAuth client ID is public
/// by design. A client *secret* is not, and must never be passed to this app:
/// anything compiled into the APK can be read out of it.
const String googleOAuthClientId = String.fromEnvironment(
  'QRSH_GOOGLE_CLIENT_ID',
);

const String googleOAuthServerClientId = String.fromEnvironment(
  'QRSH_GOOGLE_SERVER_CLIENT_ID',
);
