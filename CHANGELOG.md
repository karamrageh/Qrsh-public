# Changelog

All notable changes to this project are documented here. Format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [Unreleased] — `QRSH-SPRINT-005` Financial Integrity & UX Hardening (2026-12-07)

### Fixed

- `FinanceService.updateAccount` now preserves an existing liability
  `AccountKind` for custom accounts. Only selecting `AccountType.liability`
  forces a liability; renaming or re-typing a custom liability no longer
  silently converts it into an asset (which previously inflated net worth).
- `DriftFinanceRepository.deleteAccount` performs the history check and the
  delete inside one Drift transaction, so a concurrent ledger write can no
  longer slip between verification and deletion.
- `AppFinanceFormat.scaled` formats negative scaled integers correctly
  (previously `-15000` rendered as `-14.5` instead of `-1.5`).
- Wealth asset menu now uses imperative action labels: **Archive asset**,
  **Restore asset** and **Delete asset** instead of past-tense status strings
  and an interpolated confirmation message.
- Wealth summary terminology no longer duplicates **Assets**: the aggregate
  indicator reads **Total assets**, while the holdings section and net-worth
  breakdown read **Asset holdings**.
- Home dashboard no longer shows the “Enable demonstration data…” prompt as the
  net-worth or journey subtitle when real data exists; it now shows dedicated
  `netWorthHint` / `journeyProgressHint` copy.
- Text controllers for the create-account, edit-account and transaction-notes
  dialogs are now owned by stateful dialog widgets and disposed with the route,
  preventing “used after being disposed” errors during close animations.

### Added

- Regression coverage for custom-liability kind preservation, archived account
  filtering and totals, atomic repository deletion, asset deletion with net
  worth recalculation, Arabic-Indic asset quantity/currency input, negative
  scaled formatting, imperative asset labels, and real-data Home hints
  (7 new tests; **128** total).
- EN/AR strings: `totalAssets`, `assetHoldings`, `archiveAsset`,
  `unarchiveAsset`, `deleteAsset`, `netWorthHint`, `journeyProgressHint`.

### Investigated

- Root-caused the Drift multi-instance debug warning: it came from tests that
  opened a second `AppDatabase` while an earlier instance was still open
  (unused group fixtures, overlapping demo/live fixtures, and fire-and-forget
  closes). Tests now close databases in order via `FinanceService.close()`, and
  the warning no longer appears in the suite. No warning suppression was added.
  A single production instance remains owned by `QrshApp`.

### Verification

- Pinned Flutter 3.50.1 / Dart 3.14.0: `dart format --output=none
  --set-exit-if-changed lib test` clean (75 files), `flutter analyze
  --fatal-infos` `No issues found!`, `flutter test` **128/128** passed with no
  Drift multi-instance warning.
- Debug APK rebuilt with `--dart-define=QRSH_FIREBASE=false`:
  `build/app/outputs/flutter-apk/app-debug.apk` (207,594,565 B, SHA-256
  `EED3DE1F071352017B3F07E910366FFC93C8F40BBEEAD11985C40347D8AB419F`),
  `com.qrsh.qrsh` `1.1.1+5`. Internal testing only; not published.
- No dependency change, version bump, schema change, remote Git operation, tag,
  commit, or release.

## [Unreleased] — `QRSH-SPRINT-004` Functional Improvements (2026-12-06)

### Added

- Keyboard-safe `QuickAddSheet`: inset-aware `AnimatedPadding`, `SafeArea`,
  scrollable content that dismisses on drag, and `next`/`done` input actions.
- Account management: editable name/type (opening balance and creation date
  remain immutable), archive/restore, and guarded permanent deletion that is
  refused whenever any transaction references the account. `MoneyPage` gains
  edit, archive and delete actions plus an archived-accounts section.
- Asset management: `Asset`, `AssetValuation`, `AssetLedger`,
  `AssetRepository`, `DriftAssetRepository`, and create/update/valuation use
  cases. Quantities use scaled integers with 4 decimal places; purchase cost and
  date are preserved; current value is the latest valuation (fallback: purchase
  cost); active asset holdings are included in net worth.
- `WealthPage` asset list with add/edit, record valuation, valuation history,
  archive/restore and delete.
- Functional gamification: centralized `XpRules`, `LevelSystem`,
  `AchievementCatalog`, idempotent XP events and persisted achievement unlocks.
  `JourneyPage` now renders the real level, XP progress, stage path,
  achievements and XP activity.
- Drift **schema v2** (`assets`, `asset_valuations`, `xp_events`,
  `achievement_unlocks`) with an additive v1 → v2 migration documented in
  [ADR-002](docs/adr/ADR-002-assets-gamification-schema.md).
- Regression tests: `quick_add_sheet_test.dart`,
  `account_management_test.dart`, `money_page_account_actions_test.dart`,
  `asset_management_test.dart`, `wealth_page_test.dart`,
  `gamification_test.dart`, and `journey_page_test.dart` (29 new tests).

### Changed

- `FinanceLedger.summary` accepts optional assets/valuations so Home, Money and
  Wealth all reflect asset-inclusive net worth.
- `AppFinanceFormat` parses decimal strings without floating-point rounding and
  adds a scaled-integer formatter for asset quantities.
- Arabic and English string catalogues extended for account, asset and
  progression UI.

### Verification

- Pinned Flutter 3.50.1 / Dart 3.14.0: `dart format --output=none
  --set-exit-if-changed lib test` clean (75 files), `flutter analyze
  --fatal-infos` `No issues found!`, `flutter test` **121/121** passed.
- Debug APK built with `--dart-define=QRSH_FIREBASE=false`:
  `build/app/outputs/flutter-apk/app-debug.apk` (207,594,565 B, SHA-256
  `7DE8DD0DBAF5660016C180864C6FADADCEDBFCFF9F985F7B46F2D96782A82029`),
  `com.qrsh.qrsh` `1.1.1+5`. Internal testing only; not published.
- No dependency addition, remote Git operation, tag, version bump, or
  production signing change.

## [Unreleased] — `QRSH-SPRINT-003` Financial Core Hardening (2026-12-05)

### Added

- Direct financial-core tests: `finance_ledger_test.dart`,
  `finance_operations_test.dart`, `finance_service_test.dart`, and the shared
  `support/finance_test_fixture.dart` (29 tests).
- `paired_deletion_test.dart` (6 tests) covering group-safe deletion.

### Fixed

- Deleting one leg of a transfer, borrowing or repayment now deletes the whole
  paired group atomically. Incomplete groups are rejected with `StateError`
  and preserved.
- Money screen now shows **Available balance** (`availableLiquidFunds`) instead
  of net worth; Wealth continues to show **Net worth**.
- Transaction deletion confirmation explains that a paired operation will be
  removed in full.

### Changed

- Riverpod Foundation committed locally as `bffa52d`
  (`chore(architecture): add Riverpod foundation`).
- Documentation reconciled: README, ROADMAP, BACKLOG, PRD, VISION,
  FINANCIAL_RULES, SECURITY, DATABASE, CHANGELOG, PROJECT_STATE.

### Verification

- Pinned Flutter 3.50.1 / Dart 3.14.0: `dart format` clean (60 files),
  `flutter analyze --fatal-infos` no issues, `flutter test` **92/92** passed.
- No schema change, dependency addition, remote Git operation, or tag.

## [1.1.1+5] — 2026-12-04 (Hotfix `QRSH-HOTFIX-001`, committed locally)

### Fixed

- `QuickAddSheet` can create an account in-place and blocks adds with no account
  selected; `FinanceService.createAccount` now returns the created `Account`.
- `FinanceService.demoValues` supplies `totalBalance`, so `MoneyPage` no longer
  renders a bare `0` with Demo Data enabled.
- Settings → About shows `1.1.1+5` from `AppBuildInfo` with an LRM marker that
  prevents RTL reversal; the commit SHA still requires `QRSH_GIT_COMMIT` at
  build time.
- Arabic category/type labels and locale-aware currency in `QuickAddSheet`,
  `MoneyPage` and `TransactionsPage`; Arabic-digit minor-unit parsing.
- `Hide balances` now masks `Net worth` on `HomePage`.
- `FinanceService` uses one `AppDatabase` instance per service via a factory
  constructor instead of creating two.

### Added

- `test/features/finance/hotfix_regression_test.dart` (5 regression tests).

### Verification

- Re-verified locally on 2026-12-04 with the pinned Flutter 3.50.1 / Dart 3.14.0
  SDK: format clean (53 files), `flutter analyze --fatal-infos` no issues,
  `flutter test` 53/53 passed.
- Debug APK was built, signature-matched, and installed in place on `M2101K6G`
  with app data preserved; device acceptance checks passed on 2026-11-30.
- No remote Git operation and no signing-configuration change.

### Notes

- Not a production store release: the Android `release` build type still uses
  debug signing (internal development only).
- Known non-blocking issue: Drift multi-instance debug warning in widget tests.

## [Unreleased]

### Local Recovery & Governance Reconciliation (`v1.1.0-recovered` — Pending Validation)

- Restored complete Git history (`9` commits from `d8701c8` through `38cf4c7`)
  from the verified local Git bundle without remote links.
- Restored `v1.1.0+4` source changes (`816a576`, tag `v1.1.0-recovered`) and
  recovered missing `assets/fonts/*.ttf` + `OFL` licenses, `analysis_options.yaml`,
  `.gitignore`, `.metadata`, `.env.example`, `CHANGELOG.md`, `.github/workflows/ci.yml`,
  and `supabase/migrations/` from the verified baseline.
- Consolidated project state into `docs/PROJECT_STATE.md` and updated governance
  rules in `AGENTS.md` and engineering documentation.
- **Validation note:** Recovered baseline `v1.1.0+4` is **not yet build-validated**
  on the local Windows environment; historical container test counts (`42/42`,
  `48/48`) are unverified locally pending Phase G3.

## [1.1.0+4] — 2026-11-27 (Recovered from Arena AI Release)

### Added & Changed (Recovered — Pending Local Validation)

- Isolated demonstration data (`AppSettingsController.defaultDemoData` defaults to
  `kDebugMode`, overridable via `--dart-define=QRSH_DEMO_DATA=true`;
  `FinanceService.initialize()` never seeds demo accounts or transactions into
  the real Drift database).
- Added `test/features/finance/demo_isolation_test.dart` (7 regression tests in
  source).
- Raised application version to `1.1.0+4` (`versionCode=4`, `versionName=1.1.0`).
- Increased Gradle/Kotlin memory caps in `android/gradle.properties` (`-Xmx768m`
  / `-Xmx256m`).

### `QRSH-002` — Sprint 2 Checkpoint (`38cf4c7`)

- Redesigned `TransactionsPage` filter bar from horizontal `ListView` to `Wrap`
  and added stable `ValueKey` identifiers (`filter-all`, `filter-type-*`,
  `filter-account-*`, `filter-category-*`, `filter-date`) alongside corrected
  test category fixtures.
- Introduced offline-first Drift SQLite financial persistence (`AppDatabase`,
  `DriftFinanceRepository`, domain ledger/use cases, `TransactionsPage`,
  `AppBuildInfo`, `app_finance_format.dart`, web `drift_worker.js` + `sqlite3.wasm`).

### Sprint 1 Hotfix 02 — Arabic localization

- Fixed the `No MaterialLocalizations found` runtime exception by registering
  `GlobalMaterialLocalizations.delegate`, `GlobalWidgetsLocalizations.delegate`,
  `GlobalCupertinoLocalizations.delegate` and the existing `AppLocalizations()`
  delegate on `MaterialApp`.
- Added `flutter_localizations`, `cupertino_ui` and `intl` as explicit
  dependencies; no router, backend, payment or state-management dependency was
  added.
- Translated remaining hardcoded demo labels, language names and dates; added
  locale-aware currency formatting with `intl`.
- Added 8 Arabic/localization regression tests covering cold starts, switching,
  Material widget localization, all destinations, Quick Add, themes, persistence
  and zero uncaught exceptions.
- Raised version to `1.0.2+3` (versionCode `3`, versionName `1.0.2`).
- Verification: format clean, analysis clean, **19 tests passed**, web build ✓,
  fresh verified kernel, ARM64 APK built and v2-signature verified.
- Delivered `artifacts/QRSH-Sprint1-Hotfix02-arm64-debug.apk` (SHA-256
  `8ae2627272213e40187021c55eee2b7c0ec8699bdd1d63f87bac89c3fb72f20e`).
- Added `docs/ARABIC_LOCALIZATION_FIX.md` and updated the verification report.
- No design token or approved visual value was changed. Sprint 2 remains stopped
  pending physical-device acceptance.

### Sprint 1 Hotfix 01 — Android acceptance fix

- Investigated the reported Sprint 0 foundation screen on the delivered APK.
  Proved the legacy string exists only in `d8701c8` / the Sprint 0.1 APK and
  not in the original Sprint 1 APK.
- Identified the enabling delivery defect: both APKs used versionCode `1` with
  the same package ID and signing certificate, so a non-replacing install can
  leave the Sprint 0 app on the device.
- Raised the app version to `1.0.1+2` (Android versionCode `2`) and added a
  visible version + Git commit identifier in Settings → About.
- Added `docs/ANDROID_ACCEPTANCE_FIX.md` and updated the verification report.
- Ran `flutter clean`, `flutter pub get`, analysis, format check, and all 10
  tests; built a fresh ARM64 APK from a verified kernel.
- Delivered `artifacts/QRSH-Sprint1-Hotfix01-arm64-debug.apk`
  (SHA-256 `26fafcb1113e5005cb925d67f31b36714b5a9186e300cbda331ae53efa87368e`).
- No emulator/device was available; physical-device acceptance is still
  pending. Sprint 2 remains stopped.

### Sprint 1 — Design System & Application Shell — COMPLETE

- Implemented the approved palette (`#0B1220`, `#579CFF`, `#142238`,
  `#93C5FD`, `#94A3B8`, `#F1F5F9`, `#F5F8FC`, `#2563EB`) as centralized tokens.
- Added IBM Plex Sans Arabic and Space Grotesk fonts; financial numbers use
  Space Grotesk.
- Added light/dark/system themes and EN/AR localization with preferences
  persisted through `SharedPreferences`.
- Added reusable cards, buttons, inputs, financial indicators, empty states,
  loading states, section headers, and a temporary text wordmark.
- Added a persistent five-destination shell (Home, Money, Quick Add, Wealth,
  Journey) with `IndexedStack` state preservation and a distinct Quick Add
  modal sheet.
- Added Onboarding, Home dashboard, Money, Wealth, Journey, Profile, Settings,
  and Quick Add visual screens with clearly labelled demonstration data.
- Added five journey stage labels only; no scoring formula or progression rule
  was invented.
- Added web preview query parameters for screenshot capture.
- Verification: format clean (31 files), `flutter analyze --fatal-infos`
  `No issues found!`, `flutter test --reporter expanded` `+9`, web build ✓,
  ARM64 debug APK built and v2-signature verified, secret scan clean.
- Produced 20 screenshots in `artifacts/screenshots/` and the Sprint 1 APK at
  `artifacts/QRSH-Sprint-1-arm64-debug.apk` (SHA-256
  `c7a58b3944d9b5767b30120f590693480092d3dd887d75335532b122e42b5642`).
- Reduced Gradle/Kotlin heap usage for the constrained sandbox without changing
  `applicationId` or signing configuration.
- Added `docs/SPRINT1_VERIFICATION.md` and updated state/roadmap/backlog/docs.
- No cloud resource was created, no Vercel deployment was made, and Sprint 2
  was not started.

### Sprint 0.1 — Verification & Stabilization

- Added `docs/CODEBASE_AUDIT.md` and
  `docs/ANDROID_BUILD_VERIFICATION.md`.
- Added downloadable artifacts: source ZIP and ARM64 debug APK in `artifacts/`.
- Preserved verification output in `artifacts/verification-logs.txt`.
- Stabilized Android build for the 1982 MiB sandbox: Gradle heap 512m,
  in-process Kotlin compilation, no daemon, one worker.
- Built and verified a debug-signed `arm64-v8a` APK
  (`com.qrsh.qrsh`, minSdk 24, targetSdk 36, SHA-256
  `b7529803d46d7d29bb7b7232dbdc1ee15c9a607e8fb0e9f08b509e9ea4524c4b`).
- Reported that the prior 19-test source and requested product features are
  missing/unverified rather than reconstructing them.
- Noted that `.git` was absent on restore and was not reinitialized.

### Added (Sprint 0 clarification)

- In-memory mock `QrRepository` with a pure-Dart domain contract, use case and
  automated tests. No UI or cloud dependency was added.
- Version-controlled `supabase/migrations/0001_foundation_schema.sql` template
  with `profiles`, `qr_items` and owner-only RLS policies. **Not applied** to
  any database.
- Explicit documentation that Supabase/PostgreSQL is the approved backend
  architecture while Vercel deployment is deferred pending approval.

### Changed (Sprint 0 clarification)

- Android Gradle wrapper now uses the smaller `gradle-9.5.0-bin.zip`
  distribution and the daemon heap was reduced from 8G to 2G to suit the
  constrained build environment.

### Notes

- No live Supabase resource was created and no credential was used.
- No Vercel deployment was made.
- APK build preparation succeeded (SDK/JDK/licenses) but the Gradle build did
  not finish; no APK is claimed. See `docs/PROJECT_STATE.md`.

## [0.1.0] — 2026-11-26

### Added

- New isolated QRSH Flutter repository with Android and Web scaffolds.
- Pinned Flutter 3.50.1 stable / Dart 3.14.0 toolchain in docs and CI.
- Feature-first clean architecture directory convention (reserved, no feature
  code).
- Centralized blue-based design tokens in `lib/core/design_tokens/`.
- Compile-time environment access and `.env.example` with empty placeholders.
- Minimal startup view and widget smoke test.
- GitHub Actions workflow for format, analysis, and tests.
- Complete Sprint 0 documentation set and agent instructions.
- Local development and Android build instructions.

### Changed

- Replaced the deprecated `package:flutter/material.dart` import path with
  `package:material_ui/material_ui.dart` as required by Flutter 3.50.
- Removed the unnecessary `cupertino_icons` dependency.

### Removed

- Generated counter demo screen and its default widget test.

### Notes

- No financial features, payment gateway, paid service, or database resource
  was added.
- The supplied GitHub repository link returned HTTP 404 and could not be
  reviewed; unapproved assumptions are marked `PROPOSAL`.
- APK build was attempted but failed because the environment has no Android
  SDK. See `docs/PROJECT_STATE.md`.
