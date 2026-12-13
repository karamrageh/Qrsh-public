/// Compile-time environment access.
///
/// Sprint 0 does not load .env files and does not require any secret at build
/// time. Values come from `--dart-define` so CI and local builds behave the
/// same. See `.env.example` and README.md.
enum AppEnvironment { dev, staging, prod }

extension AppEnvironmentX on AppEnvironment {
  String get value => name;
}

/// Resolves and exposes the current build environment.
abstract final class AppConfig {
  static const String environmentName = String.fromEnvironment(
    'QRSH_ENV',
    defaultValue: 'dev',
  );

  static AppEnvironment get environment => switch (environmentName) {
    'staging' => AppEnvironment.staging,
    'prod' => AppEnvironment.prod,
    _ => AppEnvironment.dev,
  };

  static bool get isDev => environment == AppEnvironment.dev;

  /// Base URL may be supplied at build time, but no default endpoint is
  /// assumed in Sprint 0. No credentials are stored in the repository.
  static const String apiBaseUrl = String.fromEnvironment('QRSH_API_BASE_URL');
}
