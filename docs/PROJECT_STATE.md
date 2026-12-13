# QRSH Canonical Project State

> **Single Authoritative State Document.** All previous status notes from the
> root `PROJECT_STATE.md` have been consolidated here.

Last updated: 2026-12-07 · Task: `QRSH-SPRINT-005` (Financial integrity and UX hardening: custom-liability kind preservation, atomic account deletion, asset labels/terminology, real-data Home hints, controller disposal, negative scaled formatting, Drift warning root cause, regression tests, Debug APK; no dependency, schema, remote Git, or release change)

---

## 1. Product Identity & Vision

- **Name:** QRSH (`com.qrsh.qrsh`)
- **Identity:** Flutter-based Arabic/English (`RTL`/`LTR`) personal & merchant
  QR-powered finance application foundation with a blue-based design system.
- **Vision summary** (see [VISION.md](VISION.md)): Build trust before
  convenience through incremental, verified releases, centralized design tokens,
  and strict separation between presentational demo overlays and real user data
  (with server-authoritative financial validation as a future `PROPOSAL`).

## 2. Current Version, Baseline & Phase

| Field | Value |
| :--- | :--- |
| **Application Version** | `1.1.1+5` (`versionName=1.1.1`, `versionCode=5` in `pubspec.yaml` & `AppBuildInfo`, committed in `QRSH-HOTFIX-001`) |
| **Release Commit (tagged)** | `d1c48ccf246965df25da31ee6f18005f850d02f5` (`d1c48cc`), annotated tag `v1.1.1-hotfix-validated` (`3ed9c02109fc1b1d4303ba0e21450ae2fdbb1dfb`) on branch `main` |
| **Build-Validated Checkpoint (Preserved)** | `fd02b881b821189cc3bfbefaf7d1086710293818` (`fd02b88`) on branch `main` |
| **Build-Validated Tag** | `v1.1.0-build-validated` (`fe32e1a85b534282f062146eda8fbd4293b2d5a5`) |
| **Previous Checkpoint** | `18f659bc403a94c5b20ac3a5fb6c914d27442d56` (`18f659b`) on branch `main` (formatting + `QRSH-BUILD-002` record) |
| **Governance Commit** | `05714e8472b13aeda14c6e25dcbc1c52c099bb23` (`05714e8`) on branch `main` |
| **Recovered Baseline Commit** | `816a5762b100ffd56a7db696c82d04fe6a603588` (`816a576`) on branch `main` |
| **Recovered Baseline Tag** | `v1.1.0-recovered` (`302ad45fac990eab873434143fb0845d8be70d3d`) |
| **Base Git History Commit** | `38cf4c76fbce71a3fc5cf22eead8ffbdda209be9` (`9` commits from `d8701c8`) |
| **Current Phase** | **`QRSH-SPRINT-005` Financial Integrity & UX Hardening — implemented and locally verified (2026-12-07).** Custom-liability kind preservation, atomic account deletion, asset menu/terminology corrections, real-data Home hints, safe controller disposal, negative scaled formatting, resolved Drift test-instance warning, `128/128` tests, clean format/analyze, Debug APK built. Not committed, tagged, pushed, or released. |
| **Latest Verification** | Format `75` files / `0` changed; `flutter analyze --fatal-infos` `No issues found!`; `flutter test` **`128/128`** passed with no Drift multi-instance warning; Debug APK `app-debug.apk` (`207,594,565` B, SHA-256 `EED3DE1F071352017B3F07E910366FFC93C8F40BBEEAD11985C40347D8AB419F`). |
| **Baseline Validation Status** | **Hotfix `1.1.1+5` Verified Locally (2026-12-04) & On-Device (2026-11-30)** — `format` (`53/53`), `analyze` (`0` issues), `test` (`53/53`), Debug APK build, cert-matched `adb install -r`, and hotfix acceptance checks passed with zero fatal crashes on device. The Drift multi-instance warning was root-caused in `QRSH-SPRINT-005` and no longer appears in the test suite; a fresh physical-device cold-launch check remains part of Sprint 005 device regression. |

> **Authorization note:** The presence of Sprint 2 code in `v1.1.0+4` does **not**
> authorize further Sprint 2 feature development without explicit approval.

## 3. Approved Local Toolchain (Windows Workstation)

| Component | Version | Location / Configuration |
| :--- | :--- | :--- |
| **Project Flutter SDK** | `3.50.1` (`stable`) | `the project Flutter SDK` (configured in `.vscode/settings.json`; invoke explicitly) |
| **Dart SDK** | `3.14.0` (`windows_x64`) | Bundled with `the project Flutter SDK` (`^3.14.0` in `pubspec.yaml`; DevTools `2.61.0`) |
| **Legacy Global Flutter** | `3.35.5` (`Dart 3.9.2`) | `the global Flutter SDK` (preserved; global `FLUTTER_ROOT`/`PATH` unchanged) |
| **Java JDK** | Temurin `17.0.21.1` | `Program Files\Eclipse Adoptium\jdk-17.0.21.10002-hotspot` (`JAVA_HOME`, `flutter config --jdk-dir`) |
| **Android Studio** | `2026.2.2` (`2026.2.2.11`) | `Program Files\Android\Android Studio` (first-run wizard disabled) |
| **Android SDK Root** | — | `the Android SDK` (`ANDROID_HOME`, `flutter config --android-sdk`) |
| **Android SDK Packages** | API `36`, Build-Tools `36.0.0`, NDK `28.2.13676358`, CMake `3.22.1`, API `35`, Build-Tools `35.0.0`, Platform-Tools `37.0.3`, Cmdline-Tools `23.0.0` | `the Android SDK` (`android-sdk-license`; CMake `3.22.1` auto-installed during `QRSH-BUILD-003` `assembleDebug`) |
| **Gradle / AGP / Kotlin** | Gradle `9.5.0`, AGP `9.3.1`, KGP `2.4.20` (root) / Kotlin compiler `2.3.20` (Build Tools API) | `android/gradle/wrapper/gradle-wrapper.properties`, `android/settings.gradle.kts`, `android/gradle.properties` (`kotlin.compiler.execution.strategy=in-process`, `kotlin.incremental=false`) |
| **Android Target Config** | `compileSdk=36`, `targetSdk=36`, `minSdk=24`, `applicationId=com.qrsh.qrsh` | `android/app/build.gradle.kts` + `FlutterExtension.kt` |
| **Physical Test Device** | Xiaomi `M2101K6G` (`63b9e12a`, Android 13 / API 33, `arm64-v8a`) | Verified via USB ADB and `scrcpy 5.0.1` (`scrcpy`) |

## 4. Implemented Features & Existing Architecture (Locally Validated 2026-12-05)

- **Architecture:** Feature-first Clean Architecture (`presentation -> domain <- data`, plus `core/` and `shared/`), using Flutter `StatefulWidget` + `ChangeNotifier` (`AppSettingsController`, `FinanceService`) and `IndexedStack` navigation in `AppShell`. See [ARCHITECTURE.md](ARCHITECTURE.md).
- **State-management foundation (`QRSH-RIVERPOD-001`, ADR-001):** `flutter_riverpod: ^3.5.0` is the approved standard for new feature code, with a single `ProviderScope` wrapping `QrshApp` in `lib/main.dart`. No production providers exist yet; providers are added per feature when needed. Existing `ChangeNotifier` features are unchanged and not migrated. See [ADR-001](adr/ADR-001-riverpod-foundation.md).
- **Design System & Localization:** Centralized tokens in `lib/core/design_tokens/`, bundled `IBM Plex Sans Arabic` and `Space Grotesk` fonts with `OFL` licenses in `assets/fonts/`, light/dark/system themes, and EN/AR localization (`flutter_localizations`, `cupertino_ui`, `intl`).
- **Screens Implemented:** `OnboardingPage`, `AppShell` + `QuickAddSheet`, `HomePage`, `MoneyPage`, `TransactionsPage` (with `Wrap` filter bar and stable `ValueKey` controls from `QRSH-002`), `WealthPage`, `JourneyPage`, `ProfilePage`, `SettingsPage`.
- **Financial Domain & Demo Isolation:** `FinanceService`, `FinanceLedger`, `Account`/`Category`/`Transaction`/`Money` (integer minor currency units), domain use cases (`AddIncome`, `AddExpense`, `AddFee`, `AddTransfer`, `AddBorrowing`, `AddRepayment`, `CreateAccount`), and `AppSettingsController.defaultDemoData` (`kDebugMode` default, isolated from real DB writes).
- **Paired-operation integrity (`QRSH-FIX-001`):** transfers, borrowing and repayment are stored as two rows sharing `group`. Deleting either leg deletes the whole group inside one database transaction; an incomplete group is rejected with `StateError` and preserved.
- **Balance terminology (`QRSH-DEBT-003`):** `MoneyPage` shows **Available balance** from `availableLiquidFunds`; `WealthPage` shows **Net worth** from `netWorth`. The ambiguous `Total balance` label is no longer used for these values.
- **Financial-core tests (`QRSH-TEST-001`):** direct unit tests for `FinanceLedger`, all six operations, `CreateAccount`, idempotency-key preservation, `FinanceService` initialization/summary/demo/disposal, plus paired-deletion tests.
- **Minimal QR Contract:** `QrEntry`, `QrRepository`, `ListQrEntries`, `InMemoryQrRepository`.
- **Keyboard-safe Quick Add (`QRSH-SPRINT-004`):** `QuickAddSheet` applies `MediaQuery.viewInsets` through `AnimatedPadding`, keeps content scrollable with `keyboardDismissBehavior: onDrag`, and uses `TextInputAction.next/done`. Covered by `quick_add_sheet_test.dart`.
- **Account management (`QRSH-SPRINT-004`):** `FinanceService.updateAccount` edits name/type while preserving opening balance and creation date; `archiveAccount` hides an account from active lists, pickers and totals; `deleteAccount` returns `AccountDeletionResult` and is refused whenever any ledger row references the account as primary or counterpart. `MoneyPage` exposes edit, archive/restore and delete, offering archive when history exists. Covered by `account_management_test.dart` and `money_page_account_actions_test.dart`.
- **Asset management (`QRSH-SPRINT-004`):** Pure-Dart `Asset`/`AssetValuation`/`AssetLedger` domain, `AssetRepository` + `DriftAssetRepository`, `CreateAsset`/`UpdateAsset`/`RecordAssetValuation` use cases. Quantities are scaled integers (4 decimals), purchase cost/date are immutable, current value is the latest valuation with purchase-cost fallback, and net worth includes active asset holdings. `WealthPage` supports add/edit/valuation/history/archive/delete. Covered by `asset_management_test.dart` and `wealth_page_test.dart`.
- **Gamification (`QRSH-SPRINT-004`):** Centralized `XpRules` (account 50, income 30, expense 30, transfer 20, borrowing 20, repayment 30, asset 50, valuation 10), `LevelSystem` thresholds, `AchievementCatalog`, idempotent `xp_events` (`eventKey` unique) and `achievement_unlocks` persistence via `DriftGamificationRepository`. `FinanceService` awards each event once; `JourneyPage` renders real level, XP progress, achievements, stage path and XP activity. Covered by `gamification_test.dart` and `journey_page_test.dart`.
- **Sprint 005 hardening (`QRSH-SPRINT-005`):** `updateAccount` keeps a custom account's existing `AccountKind` unless `AccountType.liability` is selected; `DriftFinanceRepository.deleteAccount` checks history and deletes in one transaction; asset menu labels are imperative (**Archive/Restore/Delete asset**); Wealth distinguishes **Total assets** (summary) from **Asset holdings** (tracked assets); Home uses `netWorthHint`/`journeyProgressHint` for real data; dialog text controllers are owned and disposed by stateful dialog widgets; `AppFinanceFormat.scaled` handles negative values; tests close databases in order, eliminating the Drift multi-instance warning without suppression. Covered by expanded account, asset, wealth, Home and gamification tests (`128` total).

## 5. Databases (Local Active vs. Planned Cloud)

- **Local Database (Implemented and locally validated):** Offline-first SQLite via **Drift** (`drift`, `drift_flutter`, `sqlite3`) in `AppDatabase` (`qrsh_finance`, schema **v2**: `accounts`, `categories`, `transactions`, `assets`, `asset_valuations`, `xp_events`, `achievement_unlocks`), `DriftFinanceRepository`, `DriftAssetRepository`, `DriftGamificationRepository`, plus Web Worker assets (`web/drift_worker.js`, `web/sqlite3.wasm`), and `SharedPreferences` for UI preferences. Schema v2 was added additively in `QRSH-SPRINT-004`; the v1 → v2 migration is tested and preserves existing rows. See [ADR-002](adr/ADR-002-assets-gamification-schema.md).
- **Planned Cloud Database (`PROPOSAL` — Not Connected):** Supabase/PostgreSQL template in `supabase/migrations/0001_foundation_schema.sql` (`profiles`, `qr_items`, RLS via `auth.uid()`). No live Supabase project, credential, or network sync exists. See [DATABASE.md](DATABASE.md).

## 6. Verification Status

### 6.1 Locally Verified Results (Phases A–G6)

| Check / Task | Result |
| :--- | :--- |
| `flutter doctor -v` | Passed for Android toolchain (`36.0.0`, `All Android licenses accepted`), Windows, Chrome, Connected device (`M2101K6G`), and Network. Expected notices: global `PATH` points to `3.35.5`, Visual Studio C++ omitted, and multiple `adb.exe` (`scrcpy\adb.exe`). |
| USB Device & Scrcpy (`63b9e12a`) | `M2101K6G` (`android-arm64`, Android `13`, API `33`, ABIs `arm64-v8a,armeabi-v7a,armeabi`) verified via ADB and `scrcpy 5.0.1` (`D3D11VA`). Prior differently signed `com.qrsh.qrsh` (cert `dba56779...`) uninstalled (`Success`) after explicit founder authorization. |
| Verified APK Installation (`QRSH-DEVICE-001` Task 4) | **PASSED** (`exit 0`, `Success`) after enabling MIUI `Install via USB`. Device package `/data/app/~~kzf_-2AmbbF_A_LVqq1ylw==/com.qrsh.qrsh-F4W_fLr49dYQZSx3dSUIgA==/base.apk`, `versionCode=4`, `versionName=1.1.0`, local debug signature `[5c0c1f95]`. |
| Cold Startup & Runtime Logs (`QRSH-DEVICE-001`) | Cold launches succeeded (`5314ms`, `5092ms`, zero `FATAL EXCEPTION`, zero `AndroidRuntime` errors for `com.qrsh.qrsh`, zero `RenderFlex overflow`, zero ANRs). Debug-only `WARNING (drift): It looks like you've created the database class AppDatabase multiple times.` logged on cold start (`PID 14619`, `14620`). |
| Recovery Manifest Verification | `169/169` recovered files matched SHA-256 (`mismatches=0`). |
| Git Baseline & Checkpoints (`816a576`, `05714e8`, `18f659b`, `fd02b88`) | `git fsck --full` clean, `git remote -v` empty; tags `v1.1.0-recovered` (`302ad45f...`) and `v1.1.0-build-validated` (`fe32e1a8...`) intact (`v1.1.0-device-validated` withheld pending defect fixes). |
| Static Secret Scan | No real API keys, tokens, passwords, keystores, or `.env` files with credentials found (including sanitized archived logs). |
| `flutter pub get --enforce-lockfile` (`QRSH-BUILD-001`) | **PASSED** (`exit 0`, `34.96s`); `pubspec.yaml` and `pubspec.lock` unchanged; `android/local.properties` points to `the project Flutter SDK`. |
| Drift Schema & Assets Inspection (`QRSH-BUILD-001`) | Read-only verification confirmed `AppDatabase` (`schemaVersion => 1`) aligns with `app_database.drift.g.dart`, `drift_finance_repository.dart`, `finance_mappers.dart`, `web/drift_worker.js` (`363283` B), `web/sqlite3.wasm` (`758836` B), and 5 bundled fonts + 2 `OFL` licenses. |
| `dart format --output=none --set-exit-if-changed lib test` (`QRSH-BUILD-003`) | **PASSED** (`exit 0`, `52` files checked, `0` changed, `1.17s`). |
| `flutter analyze --fatal-infos --no-pub` (`QRSH-BUILD-003`) | **PASSED** (`exit 0`, `No issues found!`, `13.36s`). |
| `flutter test --reporter expanded --no-pub` (`QRSH-BUILD-003`) | **PASSED** (`exit 0`, `48/48` tests passed across `9` test files, `12.75s`). Non-fatal Drift debug warning observed; recorded in Section 8. |
| Kotlin Recovery (`fd02b88` / `QRSH-BUILD-003`) | Added `kotlin.incremental=false` to `android/gradle.properties`. Isolated `:shared_preferences_android:compileDebugKotlin --info` **PASSED** (`exit 0`, `29.65s`, `IN_PROCESS`). |
| `flutter build apk --debug --target-platform android-arm64 --no-pub` (`QRSH-BUILD-003`, Phase G5) | **PASSED** (`exit 0`, `259.24s` / Gradle `256.1s`). Produced `build/app/outputs/flutter-apk/app-debug.apk` (`95,513,471` B / `91.09 MiB`, SHA-256 `47b3f7ec19b97801066404a798e1d70b8b994a2b958de23b284cdc6edc5c5c4a`; packaged native ABIs `'arm64-v8a'`, `'armeabi-v7a'`, `'x86_64'`). |
| APK Verification (`aapt2` + `apksigner`, `QRSH-BUILD-003`) | `com.qrsh.qrsh` `versionCode=4`, `versionName=1.1.0`, `minSdkVersion=24`, `targetSdkVersion=36`, `application-debuggable`, native ABIs `'arm64-v8a' 'armeabi-v7a' 'x86_64'`; `apksigner` **Verifies** (v2 scheme, signer `CN=Android Debug`, cert SHA-256 `415768114d28475819c52d2bf7c13968636cc875e26b05836399a433f94717d9`). |
| Local Build Archive (`QRSH-BUILD-003`) | Archived to `a local backup+4-local-arm64-debug.apk` (filename retained from build run; binary packages `'arm64-v8a'`, `'armeabi-v7a'`, `'x86_64'`) with matching SHA-256, `SHA256SUMS.txt`, verification reports, config, and sanitized logs. |

### 6.2 Physical Device Acceptance Results (`QRSH-DEVICE-001` Task 5 on `M2101K6G`)

> These are **pre-hotfix** (`1.1.0+4`) baseline results from 2026-11-30. Several
> defects listed below were subsequently addressed by `QRSH-HOTFIX-001`
> (`1.1.1+5`); see Section 6.3 and Section 8 for current status.

- **Passed (ADB / UIAutomator / screenshots / `logcat`):** Startup (`COLD` `5314ms` & `5092ms`), Bottom Navigation (5 tabs AR/EN), Journey (5 stages), English LTR layout, Dark/Light Theme switching, Demo Data Isolation (preview toggle leaves real DB records `+250`/`-100` intact), Persistence across `am force-stop` cold restart (onboarding dismissed, locale/theme/demo-off & SQLite entries persisted), Zero screen overflow / layout errors, Zero fatal crashes.
- **Failed or Partial due to Defects / Coverage Limits:**
  - **Account Creation (FAIL — High):** No UI exists in `lib/` calling `FinanceService.createAccount`.
  - **Money Section / Income & Expense Recording / Quick Add (PARTIAL — High/Medium):** `QuickAddSheet` recorded synthetic Expense (`100`) and Income (`250`) into Drift with zero accounts (`لا توجد حسابات بعد`), leaving `Net worth` / `Total balance` at `0.00` while listing transactions; in Demo mode, `Total balance` displays `'0'` (`demo['totalBalance']` missing in `FinanceService.demoValues`). `Transfer`/`Borrowing`/`Repayment`/`Fee` submissions were not individually tested.
  - **Transaction Filtering (PARTIAL — Medium):** Type filters (`إضافة دخل`, `إضافة مصروف`) filtered correctly; Category chips (`Income`, `Expense`, `Transfer`, `Fee`) remain English in Arabic RTL, and `TransactionsPage` displays `EGP` (with trailing minus `EGP 100.00-` in RTL) instead of `ج.م.`. Search bar, Account, Category, and Date chips were not exercised individually.
  - **Settings & About (PARTIAL — Medium):** Settings switches work, but About displays hardcoded stale `Version 1.0.2+3` (`3+1.0.2` reversed in RTL) and `Build commit unknown`.
  - **Home / Hide Balances & Wealth (PARTIAL — Low):** `Hide balances` masked `Income`/`Expenses` to `••••••` while `Net worth` (`EGP0.00`) remained visible; `WealthPage` `Assets`/`Liabilities` stay `0.00` even in Demo mode (live DB only) and align as half-width right-aligned cards in a vertical column.
  - **Onboarding Language Toggle & Physical Radio-Off Offline Test (NOT EXECUTED EXPLICITLY):** Onboarding entry & persistence passed, but tapping `Language` on Onboarding before `Get started` and disabling device Wi-Fi/cellular radios physically were left for manual interaction in `scrcpy` (core app operated 100% locally offline).
- **Tag Status:** `v1.1.0-device-validated` **not created** (requires defect remediation or explicit founder acceptance + approval).

### 6.3 Hotfix Validation Results (`QRSH-HOTFIX-001` — `v1.1.1+5`)

| Check / Step | Actual Observed Result |
| :--- | :--- |
| Formatting (`dart.exe --suppress-analytics format --output=none --set-exit-if-changed lib test`) | **PASSED** (`exit 0`, `53` files checked, `0` changed, `0.47s`). |
| Static Analysis (`dart.exe --suppress-analytics analyze --fatal-infos`) | **PASSED** (`exit 0`, `No issues found!`). |
| Test Suite (`flutter.bat test --reporter expanded --no-pub`) | **PASSED** (`exit 0`, `53/53` tests passed including 5 new tests in `test/features/finance/hotfix_regression_test.dart`). |
| APK Build (`flutter.bat build apk --debug --dart-define=QRSH_GIT_COMMIT=fd02b88`) | **PASSED** (`exit 0`, `262.9s`). Output: `build\app\outputs\flutter-apk\app-debug.apk` (`168,693,229` B, SHA-256 `121A4A03EC1C487742E098ABE241ACBD24C9EB5D7A1E510DF6780778128E8CE5`). |
| APK Metadata & Signing (`aapt2` & `apksigner`) | `com.qrsh.qrsh` `versionCode=5`, `versionName=1.1.1`, `minSdkVersion=24`, `targetSdkVersion=36`; Signer `CN=Android Debug`, SHA-256 `415768114d28475819c52d2bf7c13968636cc875e26b05836399a433f94717d9` (exact match with installed device APK). |
| In-Place Device Install (`adb -s 63b9e12a install -r ...`) | **PASSED** (`exit 0`, `Success`). `versionCode=5`, `versionName=1.1.1`, `firstInstallTime` preserved (`2026-11-30 02:45:55`), `lastUpdateTime` `2026-11-30 11:18:10`. No `uninstall` or `pm clear`. |
| Device Acceptance Checks (`M2101K6G` / `63b9e12a`) | Cold launch `3034ms` (`Status: ok`), zero `FATAL` / `AndroidRuntime` / `RenderFlex` / `WARNING (drift)` in `logcat`, `Hide balances` masks `Net worth` (`••••••`), `MoneyPage` `Total balance` renders `EGP103,430.00` in Demo mode, `QuickAddSheet` displays `Create account` / `إنشاء حساب` and pinned `Add`/`Close` buttons, and `Settings` About renders `Version ‎1.1.1+5` / `الإصدار ‎1.1.1+5` and `fd02b88` without RTL reversal. |
| Quality-gate re-verification (`2026-12-04`, same project SDK) | **PASSED** — `dart format --output=none --set-exit-if-changed lib test` (`exit 0`, 53 files, 0 changed, 2.45s); `flutter analyze --fatal-infos --no-pub` (`exit 0`, `No issues found!`, 87.5s); `flutter test --reporter expanded --no-pub` (`exit 0`, `53/53`, ~15s). Known non-fatal Drift multi-instance debug warning still appears in widget-test logs. |
| Local commit & tag (`QRSH-HOTFIX-001`) | **DONE** — release commit `d1c48ccf246965df25da31ee6f18005f850d02f5` (`d1c48cc`), annotated tag `v1.1.1-hotfix-validated` (`3ed9c02109fc1b1d4303ba0e21450ae2fdbb1dfb`) on branch `main`; no remote Git operation; previous checkpoint `v1.1.0-build-validated` preserved. SHAs recorded here in a docs-only follow-up commit. |

### 6.4 Riverpod Foundation Validation (`QRSH-RIVERPOD-001` — 2026-12-04)

Scope: `flutter_riverpod` dependency + one root `ProviderScope` + foundation
tests + documentation. No feature, Finance, UI, or schema change. No commit, tag,
push, or remote Git operation was performed.

| Check / Step | Actual Observed Result |
| :--- | :--- |
| Baseline before changes | `git status` showed only pre-existing untracked `.agents/`, `Qrsh_Competitive_Research/`, `graphify-out/`; `HEAD = a66f7b6`. `format` 53 files / 0 changed, `analyze --fatal-infos --no-pub` `No issues found!`, `test --no-pub` `53/53` passed. |
| Dependency resolution (`flutter.bat pub get`) | **PASSED** — `Changed 3 dependencies!` Added `flutter_riverpod 3.5.0`, `riverpod 3.5.0`, `state_notifier 1.0.0`. No existing package version changed. |
| `pubspec.lock` review (`git diff -- pubspec.lock`) | **EXPECTED ONLY** — `+24` lines, three new blocks (`flutter_riverpod` direct main, `riverpod` transitive, `state_notifier` transitive). Zero modifications to existing locked versions. |
| Root scope (`lib/main.dart`) | `runApp(const ProviderScope(child: QrshApp()));` — one `ProviderScope`, `QrshApp` unchanged. |
| Foundation tests | `test/core/riverpod/provider_container_test.dart` (`3/3` passed: read, `overrideWithValue`, `ref.onDispose`) and `test/app/provider_scope_test.dart` (`1/1` passed: `QrshApp` boots under `ProviderScope` with in-memory settings/DB). |
| Test suite (`flutter.bat test --reporter expanded --no-pub`) | **PASSED** — `57/57` tests passed across `12` test files (`53` pre-existing + `4` new). No pre-existing test was modified. |
| Static analysis (`flutter.bat analyze --fatal-infos --no-pub`) | **PASSED** — `No issues found!` (`5.3s`). |
| Formatting (`dart.bat format --output=none --set-exit-if-changed lib test`) | First run after writing new code reported `2` changed (`lib/main.dart`, `test/app/provider_scope_test.dart`); `dart format` was applied, then the check **PASSED** — `55` files checked, `0` changed. |
| Non-fatal observations | A transient `Failed to clean up asset directory build\unit_test_assets` message appeared once when running a single test file, and the known Drift multi-instance debug warning remains in widget-test logs. Neither affects test results; no suppression was added. |
| Git state | Working tree contains only the intended changes (`pubspec.yaml`, `pubspec.lock`, `lib/main.dart`, two new test files, three docs). **No commit, tag, push, or remote operation.** |

### 6.5 Sprint 3 Financial Core Hardening Validation (`QRSH-SPRINT-003` — 2026-12-05)

Scope: local Riverpod checkpoint, financial-core tests, paired-deletion
integrity, Available Balance / Net Worth terminology, documentation
reconciliation. No schema change, dependency addition, push, tag, auth, or sync.

| Check / Step | Actual Observed Result |
| :--- | :--- |
| Riverpod checkpoint (`QRSH-GIT-001`) | **DONE** — local commit `bffa52d` (`chore(architecture): add Riverpod foundation`), exactly 8 approved files; no push, no tag; untracked `.agents/`, `Qrsh_Competitive_Research/`, `graphify-out/` left untouched. |
| New financial-core tests (`QRSH-TEST-001`) | **ADDED** — `finance_test_fixture.dart`, `finance_ledger_test.dart`, `finance_operations_test.dart`, `finance_service_test.dart` (`29` tests). |
| Paired-deletion tests (`QRSH-FIX-001`) | **ADDED** — `paired_deletion_test.dart` (`6` tests): transfer/borrowing/repayment group deletion, ungrouped deletion, incomplete-group rejection, no partial state. |
| Focused finance suite | **PASSED** — `flutter test test/features/finance --reporter expanded --no-pub` → `61/61` tests. |
| Full test suite | **PASSED** — `flutter test --reporter expanded --no-pub` → **`92/92`** tests across `16` test files (`57` previous + `35` new). |
| Static analysis | **PASSED** — `flutter analyze --fatal-infos --no-pub` → `No issues found!`. |
| Formatting | **PASSED** — `dart format --output=none --set-exit-if-changed lib test` → `60` files checked, `0` changed. |
| Paired deletion behavior | Deleting one leg of a grouped operation deletes both rows atomically; a group with fewer than two rows throws `StateError` and preserves data. UI confirmation explains the complete paired operation will be deleted. |
| Balance terminology | `MoneyPage` label is `availableBalance` (`availableLiquidFunds`); `WealthPage` keeps `netWorth`; ambiguous `Total balance` no longer used for these values. |
| Documentation | Reconciled README, ROADMAP, BACKLOG, PRD, VISION, FINANCIAL_RULES, SECURITY, DATABASE, CHANGELOG, and this canonical state file. |
| Non-fatal observation | Known Drift multi-instance debug warning remains in widget-test logs; no suppression added. |

### 6.6 Sprint 4 Functional Improvements Validation (`QRSH-SPRINT-004` — 2026-12-06)

Scope: keyboard-safe Quick Add, account edit/archive/guarded delete, asset
management with Drift schema v2, functional XP/levels/achievements, regression
tests, Debug APK. No dependency addition, remote Git operation, tag, release, or
production signing change. Work remains uncommitted in the working tree.

| Check / Step | Actual Observed Result |
| :--- | :--- |
| Keyboard handling | `QuickAddSheet` applies the view inset via `AnimatedPadding` + `SafeArea` and scrolls on drag; `quick_add_sheet_test.dart` passes with keyboard open and closed. |
| Account management | `updateAccount` preserves opening balance/creation date; archive hides an account from active lists and totals; permanent delete is blocked for primary and counterpart references and offers archive. `account_management_test.dart` (`8`) + `money_page_account_actions_test.dart` (`2`) passed. |
| Schema v2 | `AppDatabase.schemaVersion` raised to `2`; additive `MigrationStrategy` creates only `assets`, `asset_valuations`, `xp_events`, `achievement_unlocks` on upgrade. Final schema, precision rules and migration strategy documented in [ADR-002](adr/ADR-002-assets-gamification-schema.md) and [DATABASE.md](DATABASE.md). |
| v1 → v2 migration test | **PASSED** — a file-backed v1 database with seeded account/category/transaction rows reopens at `user_version = 2`, preserves all rows unchanged, and accepts new asset rows. |
| Asset behavior tests | **PASSED** — purchase cost/date preservation, latest-valuation current value, same-day valuation upsert, archived exclusion from net worth, validation, currency match, and delete isolation from financial history (`10` tests). |
| Gamification tests | **PASSED** — exact XP awards, once-only idempotency across repeats and restarts, centralized level thresholds, all eight achievement unlocks, and real (non-fabricated) Journey UI (`5` tests). |
| Wealth UI tests | **PASSED** — add-asset dialog persists an asset and valuation dialog updates current value (`2` tests). |
| Formatting | **PASSED** — `dart format --output=none --set-exit-if-changed lib test` → `75` files checked, `0` changed. |
| Static analysis | **PASSED** — `flutter analyze --fatal-infos --no-pub` → `No issues found!`. |
| Full test suite | **PASSED** — `flutter test --reporter expanded` → **`121/121`** tests across `23` test files. |
| Debug APK build | **PASSED** — `flutter build apk --debug --dart-define=QRSH_FIREBASE=false` → `build\app\outputs\flutter-apk\app-debug.apk` (`207,594,565` B, SHA-256 `7DE8DD0DBAF5660016C180864C6FADADCEDBFCFF9F985F7B46F2D96782A82029`), `com.qrsh.qrsh`, `1.1.1+5`. Internal/local testing only; not published and not a production release. |
| Non-fatal observation | The known Drift multi-instance debug warning still appears in widget-test logs; no suppression was added. |

### 6.7 Sprint 5 Financial Integrity & UX Hardening Validation (`QRSH-SPRINT-005` — 2026-12-07)

Scope: custom-liability kind preservation, atomic account deletion, asset menu
labels/terminology, real-data Home hints, text-controller disposal, negative
scaled formatting, Drift warning investigation, regression tests and Debug APK.
No dependency change, version bump, schema migration, remote Git operation,
commit, tag, or release. Work sits on top of the uncommitted Sprint 4 changes.

| Check / Step | Actual Observed Result |
| :--- | :--- |
| Custom-liability update | **PASSED** — renaming a `custom` liability keeps `AccountKind.liability`; re-typing to `wallet` also keeps the liability kind; net worth stays negative. Covered in `account_management_test.dart`. |
| Atomic deletion | **PASSED** — repository history check and delete run in one `_db.transaction`; blocked deletes leave the account and both paired rows intact. Covered by direct repository regression. |
| Asset deletion / net worth | **PASSED** — deleting a valued asset removes its holdings from net worth (`156,000.00` → `101,000.00`) while financial accounts and transactions remain unchanged. |
| Asset labels/terminology | **PASSED** — menu shows **Archive asset** / **Restore asset** / **Delete asset**; Wealth shows **Total assets** and **Asset holdings** with no duplicate **Assets** heading. AR labels localized. |
| Home real-data subtitle | **PASSED** — with a real account, Home shows `netWorthHint` and `journeyProgressHint` instead of the demo-preview prompt. |
| Arabic-Indic input / negative scaling | **PASSED** — `١٢٥٫٥٠٠٠`, `۵۰`, `٠٫٥` and `١٬٢٥٠٫٢٥` parse correctly; `scaled(-15000, 4)` renders `-1.5`. |
| Drift warning root cause | **RESOLVED in tests** — warning came from overlapping `AppDatabase` instances (unused group fixtures, demo/live fixtures in one test, fire-and-forget closes). Tests now await ordered `FinanceService.close()`; full suite emits no warning. No suppression flag added. Physical-device cold-launch re-check remains. |
| Formatting | **PASSED** — `dart format --output=none --set-exit-if-changed lib test` → `75` files checked, `0` changed. |
| Static analysis | **PASSED** — `flutter analyze --fatal-infos` → `No issues found!`. |
| Full test suite | **PASSED** — `flutter test --reporter expanded` → **`128/128`** tests across `23` test files, no Drift multi-instance warning. |
| Debug APK build | **PASSED** — `flutter build apk --debug --dart-define=QRSH_FIREBASE=false` → `build\app\outputs\flutter-apk\app-debug.apk` (`207,594,565` B, SHA-256 `EED3DE1F071352017B3F07E910366FFC93C8F40BBEEAD11985C40347D8AB419F`), `com.qrsh.qrsh`, `1.1.1+5`. Internal/local testing only; not published and not a production release. |

## 7. Historical Timeline (Consolidated)

- **Sprint 0 (`d8701c8`)**: Initial Flutter scaffold, blue design tokens, `QrRepository` contract + in-memory mock, CI workflow, `.env.example`, and SQL/RLS template.
- **Sprint 0.1**: First Android build verification and stabilization of Gradle/Kotlin heap settings for constrained environments.
- **Sprint 1 (`59c001d`) + Hotfix 01 (`542c15f`, `1.0.1+2`) + Hotfix 02 (`3a3a198`..`8e4266e`, `1.0.2+3`)**: Design system, bilingual EN/AR themes, 5-destination shell, `AppBuildInfo`, Arabic `MaterialLocalizations` fix, and static APK verification (`sprint1-hotfix02-baseline`).
- **`QRSH-002` (`38cf4c7` — from root `PROJECT_STATE.md`)**: Sprint 2 recovery checkpoint fixing `TransactionsPage` filter chips (`ListView` -> `Wrap`) and adding stable `ValueKey`s (`filter-all`, `filter-type-*`, `filter-account-*`, `filter-category-*`, `filter-date`) plus `cat-expense` fixture fix. Historical container note reported `+42` tests passing at `38cf4c7`.
- **Release `1.1.0+4` & Local Recovery (`816a576`, `v1.1.0-recovered`)**: Recovered `v1.1.0+4` demo-data isolation changes (`app_settings_controller.dart`, `finance_service.dart`, `demo_isolation_test.dart`, `gradle.properties`, `pubspec.yaml`), missing `assets/fonts/` + `OFL` licenses, and root configs into `the project root`.

## 8. Known Issues, Risks & Unapproved Proposals

- **Known issues, defects & technical debt:**
  1. **Account creation UI & orphaned transactions (RESOLVED in `QRSH-HOTFIX-001`):** `QuickAddSheet` now offers `Create account` / `إنشاء حساب` through a dialog that calls `FinanceService.createAccount` and auto-selects the new account; adding without an account is blocked with `selectAccountRequired`. Previously, transactions were submitted with an empty `accountId`. Covered by `hotfix_regression_test.dart`.
  2. **Broken `Total balance` key in `MoneyPage` Demo mode (RESOLVED in `QRSH-HOTFIX-001`; terminology updated in `QRSH-SPRINT-003`):** `FinanceService.demoValues` supplies `totalBalance` from `availableLiquidFunds` with locale-aware currency formatting. Live `MoneyPage` now labels the value **Available balance** and maps it to `availableLiquidFunds` (`QRSH-DEBT-003`); `WealthPage` continues to label `netWorth` as **Net worth**.
  3. **About metadata & RTL bidi version inversion (RESOLVED in `QRSH-HOTFIX-001`):** `AppBuildInfo` reports `1.1.1` / `5` and `SettingsPage` inserts an LRM marker before the version and commit labels. The commit SHA still requires the `QRSH_GIT_COMMIT` dart-define at build time (default `unknown`).
  4. **Arabic category labels & currency inconsistency (RESOLVED in `QRSH-HOTFIX-001`):** `AppStrings.localizedCategoryName`, `transactionTypeLabel` and locale-aware `s.currency` are used by `QuickAddSheet`, `MoneyPage` transaction titles and `TransactionsPage` filter chips/amounts; `AppFinanceFormat.parseMinorUnits` handles Arabic digits; `QuickAddSheet` documents that no action is a preview.
  5. **Balance masking gaps (PARTIALLY RESOLVED in `QRSH-HOTFIX-001`):** `Hide balances` now masks `Net worth` on `HomePage` (regression-tested). `WealthPage` summary cards still show `0.00` in Demo mode and render half-width on the right in Arabic RTL.
  6. **Drift multi-instance debug warning (ROOT-CAUSED in `QRSH-SPRINT-005`; device re-check pending):** the test-suite warning was caused by overlapping `AppDatabase` instances in test fixtures and fire-and-forget closes. Tests now await ordered shutdown through `FinanceService.close()`, and the full suite runs without the warning. Production still creates exactly one `AppDatabase` in `_QrshAppState.initState`; a fresh physical-device cold-launch check is listed in the Sprint 005 device regression checklist. No `dontWarnAboutMultipleDatabases` suppression was added.
  7. **Kotlin incremental compilation disabled (`kotlin.incremental=false` in `android/gradle.properties`):** Required on this cross-drive workstation (`C:` project vs `the pub cache`) because Kotlin/JVM incremental compilation throws `IllegalArgumentException: this and base files have different roots` for plugins with `.kt` sources on `D:`. Legacy property `kotlin.daemon.enabled=false` also remains in `android/gradle.properties` though unrecognized by KGP `2.3.20`/`2.4.20`.
  8. **Debug signing on `release` buildType:** `android/app/build.gradle.kts` signs `release` with `signingConfigs.debug` (prohibited for production/store distribution).
  9. **Duplicate `adb.exe` & explicit Flutter SDK invocation:** `adb` coexists behind Platform-Tools, and global `PATH` still points `flutter` to `the global Flutter SDK` (`3.35.5`).
  10. **Paired-operation single-leg deletion (RESOLVED in `QRSH-SPRINT-003`):** `DriftFinanceRepository.deleteTransaction` now deletes the whole `group` atomically; incomplete groups are rejected and preserved. Covered by `paired_deletion_test.dart`.
- **Unapproved `PROPOSAL` items:**
  - Reserved feature slices (`identity`, `catalog`, `checkout`, `ledger` — `.gitkeep` only).
  - Live Supabase/PostgreSQL integration, authentication, and migration execution (`0001_foundation_schema.sql`).
  - Real QR scanning/generation UI, payment gateways, Vercel deployment, production release keystore setup, and any further Sprint 2+ product features.

## 9. Approved Tasks & Next Authorized Action

- **Completed / Executed:** `QRSH-ENV-002/003` (Phases A–D), `QRSH-SRC-001/002/003` (Phases E–F), `QRSH-BASE-001/002` (Phase G1, `816a576`, `v1.1.0-recovered`), `QRSH-GOV-001` (Phase G2, `05714e8`), `QRSH-BUILD-001/002/003` (Phases G3–G5, `18f659b`, `fd02b88`, `v1.1.0-build-validated`), `QRSH-DEVICE-001` (Phase G6 physical-device baseline testing on `M2101K6G`), `QRSH-HOTFIX-001` (`v1.1.1+5` fixes, `53/53` tests, Debug APK build, data-preserving `adb install -r`, device acceptance checks, local release commit and tag `v1.1.1-hotfix-validated`), `QRSH-RIVERPOD-001` (Riverpod 3 foundation; committed as `bffa52d` under `QRSH-GIT-001`), `QRSH-SPRINT-003` (`QRSH-TEST-001`, `QRSH-FIX-001`, `QRSH-DEBT-003`, `QRSH-DOC-001`; `92/92` tests, analyze clean, format clean), `QRSH-SPRINT-004` (keyboard-safe Quick Add, account edit/archive/guarded delete, Drift schema v2 asset management, functional XP/levels/achievements, `121/121` tests, Debug APK; uncommitted), and `QRSH-SPRINT-005` (financial-integrity and UX hardening, `128/128` tests, no Drift warning, Debug APK; uncommitted).
- **Next authorized action (pending founder review):**
  1. Review the Sprint 4 + Sprint 5 working-tree changes; no commit/tag/push was performed.
  2. Optionally install the new Debug APK on the internal test device — it is not a production build and must not be published.
  3. Run the Sprint 005 physical-device regression checklist (account edit/retype, archived filtering, asset archive/restore/delete, Net Worth recalculation, Arabic-Indic input, AR/EN labels and RTL, XP persistence, cold-launch logcat).
  4. Decide the fate of untracked artefacts (`.agents/`, `Qrsh_Competitive_Research/`, `graphify-out/`) — left untouched.
  5. No further product feature, schema, dependency, auth, or sync work is authorized without a new explicit approval.
