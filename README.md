# QRSH

A personal finance app for Arabic-first users, built in Flutter. QRSH means
"piastre": the smallest unit of money, the part that gets rounded away.

The idea is that a person should be able to see one honest number, what they own
minus what they owe, and know exactly where it came from.

Arabic and English, right-to-left and left-to-right, light and dark, offline
first.

## What works today

- Onboarding, then a four-destination shell with a quick-add action.
- Home, Money, Wealth and Journey screens, reading from a local database.
- A double-entry ledger in `lib/features/finance/` that computes assets,
  liabilities, net worth and monthly cash flow from accounts and transactions.
- Offline-first persistence with Drift over SQLite. No network required.
- Light, dark and system themes. English and Arabic, with locale-aware number
  and currency formatting.
- A demo data mode, clearly labelled, so the screens can be seen without
  entering real figures.

## What is not built yet

- No backend. Supabase/Postgres is a proposal in `supabase/migrations/`, not
  connected.
- No authentication, no accounts, no sync. Everything is local.
- No QR scanning or checkout. `lib/features/qr/` has the domain contract and an
  in-memory mock only.
- No app icon or brand assets in the build yet. The design system exists as a
  specification; the tokens are being migrated to it.
- The design tokens are mid-migration. See `docs/TOKEN_MIGRATION.md`.

## Build it

Requires Flutter 3.50.1 stable.

```
flutter pub get
flutter run
```

Verify it:

```
dart format --output=none --set-exit-if-changed lib test
flutter analyze --fatal-infos
flutter test
```

CI runs exactly those three on every push to `main`.

## Architecture in brief

```
lib/
  app/            root widget, locale and theme selection
  core/
    design_tokens/  palette, typography, spacing, theme
    localization/   EN/AR catalogue, intl formatting
    settings/       persisted preferences
  features/
    finance/        domain entities, ledger, use cases, Drift persistence
    shell/          navigation frame and quick add
    home/ money/ wealth/ journey/ onboarding/ profile/ settings/ transactions/
  shared/widgets/
```

Feature-first. Each feature owns its `presentation/`; the finance feature also
owns `domain/` and `data/`. The ledger is pure functions over entities, so it can
be tested without a widget tree or a database. Money is an integer value type in
minor units, never a floating point number.

State is Riverpod, recorded in `docs/adr/ADR-001-riverpod-foundation.md`.

More: `docs/ARCHITECTURE.md`, `docs/DATABASE.md`, `docs/SECURITY.md`,
`docs/DEVELOPMENT.md`.

## Licence

Copyright 2026 QRSH. All rights reserved.

The source is published for review and reference. No rights are granted: no use,
copying, modification, distribution or commercial use without a separate written
agreement. See [LICENSE](LICENSE).
