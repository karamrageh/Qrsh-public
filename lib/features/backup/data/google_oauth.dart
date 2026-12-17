/// The OAuth client this app signs in with, in one place.
///
/// An Android OAuth client ID is not a secret: it names the app, and Google
/// only honours it for an APK signed with the certificate registered against
/// it. It is a build-time value rather than a constant buried in a screen so
/// that a different build can point at a different client without editing code:
///
///     flutter build apk --dart-define=QRSH_GOOGLE_CLIENT_ID=<id>
///
/// The default is the client registered for package `com.qrsh.qrsh` and the
/// certificate the release build is signed with.
const String googleAndroidClientId = String.fromEnvironment(
  'QRSH_GOOGLE_CLIENT_ID',
  defaultValue: '565855725530-p7jjesjfc7msulb67s1drsp8tb7a1i0a.apps.googleusercontent.com',
);
