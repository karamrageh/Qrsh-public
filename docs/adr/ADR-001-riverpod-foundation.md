# ADR-001: Riverpod 3 Foundation

- **Status:** Accepted
- **Date:** 2026-12-04
- **Task:** `QRSH-RIVERPOD-001`
- **Deciders:** Founder
- **Scope:** State-management foundation only

## Context

Qrsh currently manages application state with built-in Flutter primitives:
`StatefulWidget` plus `ChangeNotifier` controllers (`AppSettingsController`,
`FinanceService`) owned by `QrshApp` and consumed through `AnimatedBuilder`.
No third-party state-management or dependency-injection package is present in
`pubspec.yaml`, and `docs/ARCHITECTURE.md` previously required explicit founder
approval before introducing one.

Future feature work (for example, a Learning slice) needs a predictable,
testable dependency-injection and state-management standard. Introducing such a
standard retroactively across existing features would be a high-risk change, so
the standard is adopted at foundation level first.

## Decision

1. **Riverpod 3 is the approved state-management and dependency-injection
   standard for new feature code.** The dependency is `flutter_riverpod: ^3.5.0`.
2. **A single `ProviderScope` wraps `QrshApp` in `lib/main.dart`.** There is one
   root scope for the application; no nested scopes are introduced at this time.
3. **No production providers are added in this task.** The provider surface is
   established as a convention and a testing pattern, not as unused scaffolding.
   Providers are introduced when a real feature needs them.
4. **Existing `ChangeNotifier` features are not migrated.** `AppSettingsController`
   and `FinanceService` remain owned by `QrshApp` exactly as before.
5. **No database, schema, Finance, or UI behaviour changes** are part of this
   decision.

## Scope

In scope for `QRSH-RIVERPOD-001`:

- `flutter_riverpod` dependency addition and lockfile update.
- One `ProviderScope` at the root of `lib/main.dart`.
- Foundation tests for `ProviderContainer` usage and for booting `QrshApp`
  underneath `ProviderScope`.
- Documentation of the standard and its conventions.

## Non-goals

Explicitly out of scope:

- Learning Foundation, Academy, XP, mastery, review scheduling, or lesson content.
- A `qrsh_learning` database, any new Drift schema, or any migration.
- Migrating `AppSettingsController` or `FinanceService` to Riverpod.
- Production providers for existing services.
- Changes to Finance, the existing UI, `AppShell`, `JourneyPage`, or localization.
- Supabase, Firebase, or cloud synchronization.
- `riverpod_generator`, `riverpod_annotation`, or additional code generation.
- A router package.
- CI, Android, or Web changes.
- Any commit, tag, push, or other remote Git operation.

## Consequences

**Positive**

- A single, documented standard exists for new feature state and DI.
- Tests can override dependencies without touching production widgets.
- Existing features keep working unchanged; the risk of this task is additive.

**Negative / accepted trade-offs**

- Until the first feature provider lands, Riverpod is present without production
  consumers. This is intentional and must not be treated as a reason to add
  speculative providers.
- Two state approaches coexist temporarily (`ChangeNotifier` legacy code and
  Riverpod for new code). This is accepted and bounded by the migration policy
  below.

## Provider architecture conventions

- **Feature-scoped placement:** providers for a feature live in
  `lib/features/<feature>/application/<feature>_providers.dart`. Cross-cutting
  providers, if ever needed, live in `lib/core/providers/`.
- **No global service locator.** Do not expose or store a global
  `ProviderContainer`.
- **No provider for legacy services** without a separately approved migration.
- **Lifecycle ownership:** any provider that owns a resource with a lifecycle
  (database handle, controller, stream subscription) must release it via
  `ref.onDispose`.
- **API choice:** `Notifier` / `AsyncNotifier` for mutable state; `Provider` for
  immutable dependencies. `StateNotifier` is not used for new code.
- **Scope discipline:** one root `ProviderScope`. Feature-level scopes require a
  new architectural decision.

## Testing pattern

- Pure provider logic: `ProviderContainer.test()`, which disposes automatically.
  Use `ProviderContainer()` directly only when a test must assert disposal.
- Widgets that read providers: wrap the widget tree in
  `ProviderScope(overrides: [...])`.
- Widgets that do not read providers (all current widgets) keep working without
  a `ProviderScope`; `test/app_smoke_test.dart` is intentionally unchanged.
- `test/core/riverpod/provider_container_test.dart` documents the container
  pattern; `test/app/provider_scope_test.dart` verifies that `QrshApp` boots
  unchanged underneath the root scope.

## Migration policy

- Migration of an existing `ChangeNotifier` feature to Riverpod requires its own
  explicit founder approval and its own task ID.
- No bulk or opportunistic migration.
- New features should adopt Riverpod from their first commit.

## Rollback

The change is additive and has no data or schema impact:

1. Restore `pubspec.yaml`, `pubspec.lock`, `lib/main.dart`, and the updated docs
   from Git.
2. Delete `test/core/riverpod/`, `test/app/provider_scope_test.dart`, and this
   ADR.
3. Run `flutter pub get`, then re-run format, analyze, and the test suite.

No database, migration, or user-data compensation is required.

## References

- `docs/ARCHITECTURE.md` — state management and dependencies sections.
- `docs/PROJECT_STATE.md` — validation results for `QRSH-RIVERPOD-001`.
- `pubspec.yaml` — `flutter_riverpod: ^3.5.0`.
