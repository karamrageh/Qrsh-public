# QRSH Architecture

> Status: Reflects recovered baseline `1.1.0+4` (`816a576`, `v1.1.0-recovered`),
> pending local Phase G3 validation. **Presence of Sprint 2 code does not
> authorize additional Sprint 2 feature development.**

## 1. Architectural style

Feature-first Clean Architecture on Flutter. Each feature is a vertical slice;
dependencies point inward:

```text
presentation → domain ← data
```

- **presentation**: widgets, pages, UI state (`OnboardingPage`, `AppShell`,
  `QuickAddSheet`, `HomePage`, `MoneyPage`, `TransactionsPage`, `WealthPage`,
  `JourneyPage`, `ProfilePage`, `SettingsPage`).
- **domain**: pure-Dart entities (`Account`, `Category`, `Transaction`, `Money`,
  `QrEntry`), ledger rules (`FinanceLedger`), repository contracts
  (`FinanceRepository`, `QrRepository`), and use cases (`AddIncome`, `AddExpense`,
  `AddFee`, `AddTransfer`, `AddBorrowing`, `AddRepayment`, `CreateAccount`,
  `ListQrEntries`).
- **data**: repository implementations and persistence (`DriftFinanceRepository`,
  `AppDatabase`, `FinanceDatabaseFactory`, `FinanceMappers`,
  `InMemoryQrRepository`).
- **core**: cross-cutting infrastructure (`config/`, `design_tokens/`,
  `localization/`, `settings/`, plus reserved `error/`, `network/`, `routing/`,
  `usecases/`, `utils/`).
- **shared**: reusable UI components (`lib/shared/widgets/qrsh_widgets.dart`).

Reserved feature directories (`identity`, `catalog`, `checkout`, `ledger`)
contain `.gitkeep` only and are **PROPOSAL** placeholders.

## 2. State management & navigation

- Built-in Flutter `StatefulWidget` + `ChangeNotifier` controllers
  (`AppSettingsController` for preferences/demo toggle, `FinanceService` for
  loaded accounts, categories, transactions, and derived ledger summary).
- Persistent navigation via `AppShell` using `IndexedStack` for primary views,
  modal `QuickAddSheet`, and `Navigator.push` for `ProfilePage` / `SettingsPage`.
- **Riverpod 3 is the approved state-management and dependency-injection
  standard for new feature code** (see
  [ADR-001](adr/ADR-001-riverpod-foundation.md)). A single `ProviderScope` wraps
  `QrshApp` in `lib/main.dart`; there is one root scope and no nested scopes.
- No production providers exist yet. Providers are introduced only when a real
  feature needs them, placed in
  `lib/features/<feature>/application/<feature>_providers.dart`. Cross-cutting
  providers, if ever required, live in `lib/core/providers/`. No global service
  locator or globally stored `ProviderContainer` is permitted.
- Existing `ChangeNotifier` controllers (`AppSettingsController`,
  `FinanceService`) are **not** migrated; they remain owned by `QrshApp`. Any
  migration requires separate founder approval and its own task ID.
- No router package is used. Any future router change requires explicit founder
  approval.

## 3. Dependencies (`pubspec.yaml` at `1.1.0+4`)

- **Runtime**: `flutter`, `flutter_localizations`, `material_ui: ^1.11.1`,
  `cupertino_ui: ^1.1.7`, `intl: ^0.20.3`, `shared_preferences: ^2.5.6`,
  `drift: ^2.35.0`, `drift_flutter: ^0.3.0`, `sqlite3: ^3.9.0`, `uuid: ^4.5.0`,
  `flutter_riverpod: ^3.5.0` (ADR-001).
- **Dev / Codegen**: `flutter_test`, `flutter_lints: ^6.0.0`,
  `drift_dev: ^2.35.0`, `build_runner: ^2.17.1`.
- Any dependency upgrade, downgrade, or addition requires explicit approval.

## 4. Data & demo-isolation flow

```text
UI widgets → FinanceService (ChangeNotifier)
               ├── demoData == true  → presentational overlay (demo_finance_data.dart)
               └── real records      → domain use cases → FinanceRepository
                                                            ↓
                                           DriftFinanceRepository → AppDatabase (SQLite)
```

- `AppSettingsController.defaultDemoData` defaults to `kDebugMode` (`false` in
  release builds; overridable via `--dart-define=QRSH_DEMO_DATA=true`).
- `FinanceService.initialize()` loads only real database records and seeds
  structural default categories idempotently; demo mode never writes to SQLite.
- A future cloud synchronization layer (Supabase/PostgreSQL) remains **PROPOSAL**
  and is not connected.

## 5. Theme, assets & localization flow

- `QrshApp` reads `AppTheme.light` / `AppTheme.dark` from
  `lib/core/design_tokens/`, which centralizes colours, spacing, dimensions,
  and typography.
- Local font assets (`assets/fonts/IBMPlexSansArabic-*.ttf`,
  `SpaceGrotesk-Variable.ttf`) and `OFL` licenses are declared in `pubspec.yaml`.
- Arabic (`ar`) RTL and English (`en`) LTR strings, `MaterialLocalizations`,
  `CupertinoLocalizations`, and `intl` currency formatting live in
  `lib/core/localization/`.

## 6. Environment & testing strategy

- `AppEnvironment` (`lib/core/config/app_environment.dart`) reads compile-time
  `--dart-define` values (`QRSH_ENV`, `QRSH_API_BASE_URL`). `AppBuildInfo`
  exposes app version/build identity.
- `test/` holds `12` unit/widget test files covering smoke startup, settings,
  localization, `QrRepository`, Drift persistence, demo-data isolation,
  `TransactionsPage` filter keys, and the Riverpod foundation.
- **Riverpod testing pattern (ADR-001):** pure provider tests use
  `ProviderContainer.test()` (auto-disposed); tests that must assert disposal
  use `ProviderContainer()` directly. Widgets that read providers are wrapped in
  `ProviderScope(overrides: [...])`. Widgets that do not read providers — all
  current widgets — continue to be tested without a `ProviderScope`, so
  `test/app_smoke_test.dart` is intentionally unchanged.
  `test/core/riverpod/provider_container_test.dart` documents the container
  pattern and `test/app/provider_scope_test.dart` verifies that `QrshApp` boots
  unchanged underneath the root scope.
- Local execution on Windows: `57/57` tests pass, `flutter analyze
  --fatal-infos` reports no issues, and `dart format` reports no changes
  (verified 2026-12-04 under `QRSH-RIVERPOD-001`).
