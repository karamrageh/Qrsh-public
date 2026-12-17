/// A loud, early check that the build carries the configuration it needs.
///
/// Two configuration gaps in a row only showed up on a device, as a refusal
/// after someone tapped sign in: the Android client missing, then the Web
/// client missing. A build that cannot sign in should say so when it starts, in
/// the debug build a developer is looking at, rather than after a tap.
///
/// This is deliberately not a security check. Everything here is public
/// configuration; the point is to fail where a developer sees it.
library;

/// Throws when either OAuth client ID is missing.
///
/// Called from `main` in debug builds only. In a release build an empty value
/// is a build that cannot sign in, which the screen says in words; in debug it
/// is a mistake to fix now.
void assertGoogleConfiguration({
  required String androidClientId,
  required String serverClientId,
}) {
  final missing = <String>[
    if (androidClientId.trim().isEmpty)
      'QRSH_GOOGLE_CLIENT_ID (the Android client)',
    if (serverClientId.trim().isEmpty) 'QRSH_GOOGLE_SERVER_CLIENT_ID (the Web client, which Android sign-in requires)',
  ];
  if (missing.isEmpty) return;
  throw StateError(
    'Google sign-in is not configured for this build. Missing: '
    '${missing.join(' and ')}. Copy env.example to .env and fill them in, then '
    'build with --dart-define-from-file=.env.',
  );
}
