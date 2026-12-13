# QRSH Security & Integrity Controls

> Status: Updated for `QRSH-SPRINT-003` (Financial Core Hardening, 2026-12-05).
> No signing, secret, database-schema or cloud configuration was changed in
> that sprint. Baseline history remains `1.1.0+4` (`816a576`,
> `v1.1.0-recovered`) with the `1.1.1+5` hotfix and `bffa52d` Riverpod
> Foundation checkpoint.

## 1. Debug vs. production signing requirements

- `android/app/build.gradle.kts` currently sets
  `buildTypes.release.signingConfig = signingConfigs.getByName("debug")` as
  inherited from the recovered project configuration.
- **Hard rule:** Production or app-store builds **must never** be published
  signed with debug credentials (`debug.keystore`).
- Before any production distribution, an approved release keystore workflow must
  be configured externally (`key.properties` / `*.jks` / `*.keystore` remain
  git-ignored in `android/.gitignore`).
- Local development debug builds on Windows sign with the workstation's local
  `the debug keystore` (which differs from any prior Arena container
  debug keystore and may require uninstalling prior test APKs before install).

## 2. Secrets & sensitive financial data handling

- **No secrets in Git:** API keys, passwords, OAuth tokens, service-role keys,
  private signing keys, `.env` / `.env.*` (other than `.env.example`),
  `*.secrets`, and `lib/secrets.dart` are strictly prohibited from commits.
- `.env.example` contains commented empty placeholders only; compile-time
  configuration uses `--dart-define` via `AppEnvironment`.
- **No real financial data in Git:** Never commit real personal balances,
  account numbers, or user transaction exports in code, tests, or fixtures.
- A static pattern scan performed in Phase G1 found zero real credentials or
  private keys in the restored repository; automated secret scanning in CI
  remains a recommended future control (`PROPOSAL`).

## 3. Local database privacy considerations

- `AppDatabase` (`qrsh_finance`) stores user financial records locally on-device
  in unencrypted SQLite (subject to OS app-sandbox isolation on Android).
- Sensitive financial data must not be logged to console/crash logs, committed
  in backups/artifacts, or exposed via debug query parameters.
- Web preview query parameters (`?theme=...&lang=...&demo=...`) affect UI
  preview state only and are not an authentication or security boundary.

## 4. Supabase & cloud migration approval requirements

- No live Supabase resource is connected and no cloud credential exists.
- Creating cloud projects, embedding publishable/anon keys, or applying SQL/RLS
  migrations (`supabase/migrations/0001_foundation_schema.sql`) requires
  **explicit founder approval**. Never embed a `service_role` key in client code.

## 5. Demo-data isolation requirements

- Demonstration data (`demo_finance_data.dart`) must remain strictly
  presentational:
  - `AppSettingsController.defaultDemoData` defaults to `false` in release
    builds (`kDebugMode` only in debug/test).
  - `FinanceService.initialize()` must never write demonstration accounts or
    transactions into `AppDatabase`.

## 6. Source archive integrity, assets & font licenses

- During recovery (`QRSH-SRC-001/002`), `qrsh-v1.1.0-source.zip` was found to
  omit `assets/fonts/` and root configs while bundling `.gradle`/`.kotlin` caches.
- **Mandatory packaging rules:**
  - Verify official or release SHA-256 checksums before importing archives.
  - Always preserve `assets/fonts/*.ttf` together with their `OFL` license
    files (`OFL-IBMPlexSansArabic.txt`, `OFL-SpaceGrotesk.txt`).
  - Maintain a `RECOVERY_MANIFEST` outside the repository when reconciling
    recovered artifacts.

## 7. Exclusion of machine-specific caches & credentials

- Never commit or transfer into clean source archives:
  - `.android/debug.keystore`, `key.properties`, `*.jks`, `*.keystore`
  - `.gradle/`, `.kotlin/`, `.dart_tool/`, `build/`, `.flutter-plugins-dependencies`
  - Machine-specific `android/local.properties`
  - Workstation IDE paths (`.vscode/settings.json` is excluded locally via
    `.git/info/exclude` rather than hardcoding machine paths into Git).
