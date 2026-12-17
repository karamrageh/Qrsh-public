/// The OAuth client this app signs in with, and the one place it is read.
///
/// The value comes from the build, never from source:
///
///     flutter build apk --dart-define-from-file=.env
///
/// with `QRSH_GOOGLE_CLIENT_ID` in `.env` (see `env.example`). On Android the
/// Google plugin ignores this value entirely: the app is identified by its
/// package name and the certificate it is signed with, which are registered
/// against the client in the Google Cloud console. iOS and web have no such
/// check, so they need the value itself.
///
/// An OAuth client ID is public by design. A client *secret* is not, and must
/// never be passed to this app: anything compiled into the APK can be read out
/// of it. A flow that needs a secret needs a server.
const String googleOAuthClientId = String.fromEnvironment(
  'QRSH_GOOGLE_CLIENT_ID',
);
