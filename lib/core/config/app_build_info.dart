/// Visible build identity for acceptance and support.
///
/// Keep these values aligned with `pubspec.yaml`. The Git commit is injected
/// at build time with:
///
///   --dart-define=QRSH_GIT_COMMIT=$(git rev-parse --short HEAD)
///
/// The default is intentionally `unknown` so a build without the define is
/// clearly identifiable in the Settings / About screen.
abstract final class AppBuildInfo {
  static const String version = '1.1.1';
  static const int buildNumber = 5;

  /// Short Git commit that produced this binary.
  static const String gitCommit = String.fromEnvironment(
    'QRSH_GIT_COMMIT',
    defaultValue: 'unknown',
  );

  static String get versionLabel => '$version+$buildNumber';

  static String get commitLabel => gitCommit.isEmpty ? 'unknown' : gitCommit;
}
