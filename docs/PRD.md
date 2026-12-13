# QRSH Product Requirements Document

Version: Sprint 1 · Date: 2026-11-26 · Status: Sprint 1 complete

## 1. Problem — PROPOSAL

QR interactions are fragmented: creation, sharing, scanning, and follow-up
actions often live in different tools with inconsistent trust signals. QRSH is
intended to unify this around a clear, blue-branded experience.

## 2. Sprint 0 goal

Create a **new**, isolated Flutter repository that can build, analyse, and test
cleanly, with documentation and CI in place. Sprint 0 is a foundation only.

## 2a. Sprint 1 goal (QRSH-001 — complete)

Deliver an approved design system and persistent application shell with
initial visual screens, bilingual RTL/LTR support, light/dark/system themes,
persisted preferences, reusable widgets, clearly labelled demonstration data,
an installable debug APK, and screenshots. No authoritative financial logic,
scoring formula, backend resource, or deployment was in scope.

## 2b. Sprint 2 (recovered) & Sprint 3 — implemented locally

The recovered `v1.1.0+4` codebase contains a working offline-first financial
core, and `QRSH-SPRINT-003` hardened it locally on 2026-12-05:

- Drift SQLite persistence (`AppDatabase`, schema v2), `FinanceLedger`,
  `FinanceService`, and six operations (income, expense, fee, transfer,
  borrowing, repayment) plus account creation.
- Live Home / Money / Wealth / Transactions screens backed by real records,
  with isolated demonstration data.
- Riverpod 3 Foundation (ADR-001) committed as `bffa52d`; no production
  providers and no `ChangeNotifier` migration.
- 29 direct financial-core tests plus 6 paired-deletion tests; suite `92/92`.
- Paired operations are deleted as one atomic group.
- Money shows **Available Balance** (`availableLiquidFunds`); Wealth shows
  **Net Worth**.

Still not implemented: authentication, cloud sync, QR generation/scanning,
budgets, real goals, recurring transactions, analytics, encryption, production
release signing.

## 3. In scope (Sprint 0)

- Flutter 3.50.1 stable project scaffold with Android and Web platforms.
- Feature-first clean architecture directory structure (empty by design).
- Centralized blue-based design tokens.
- Minimal startup view and one widget smoke test.
- Format, analyse, and test GitHub Actions workflow.
- Environment configuration template with no credentials.
- In-memory mock repository + domain contract with automated tests.
- Version-controlled SQL migration/RLS template (not applied to any database).
- Documentation set and changelog.
- Documented local and Android build instructions.

## 4. Out of scope (Sprint 0)

- QR generation, scanning, upload, or history.
- Authentication, user profiles, merchant onboarding.
- Catalogue, cart, checkout, wallet, balance, payouts, or ledger.
- Payment gateway integration or any paid service.
- Database/backend resource creation or migrations.
- Production release, signing, and store deployment.

## 5. Functional requirements

| ID | Requirement | Status |
| --- | --- | --- |
| FR-01 | App starts and renders a minimal startup view. | Implemented |
| FR-02 | App uses centralized blue design tokens. | Implemented |
| FR-03 | Build environment is configurable via `--dart-define`. | Implemented |
| FR-04 | Automated format, analysis, and test checks run in CI. | Implemented |
| FR-05 | In-memory mock QR repository behind a domain contract. | Implemented |
| FR-06 | Version-controlled Supabase schema/RLS template. | Implemented (not applied) |
| FR-07 | Core QR/product journey (UI, scanning, backend). | Deferred — PROPOSAL |

## 6. Non-functional requirements

| ID | Requirement | Status |
| --- | --- | --- |
| NFR-01 | `flutter analyze --fatal-infos` passes. | Implemented |
| NFR-02 | Dependency set limited to SDK packages + `flutter_lints` + required material package. | Implemented |
| NFR-03 | No credential in repository history or files. | Implemented for Sprint 0 files |
| NFR-04 | Docs match code and state. | Implemented |
| NFR-05 | Accessibility and localization targets. | EN/AR + contrast/touch targets implemented; full device audit deferred |

## 7. User stories — PROPOSAL (not approved for implementation)

- As a consumer, I want to scan a QR code and understand what it will do before
  I confirm.
- As a merchant, I want to create branded QR codes so customers can reach the
  right action.
- As an operator, I want an audit trail so I can investigate disputed activity.

## 8. Acceptance criteria for Sprint 0

- Dependency resolution succeeds.
- Formatting check passes.
- Flutter analysis passes.
- Smoke test passes.
- Architecture and documentation are consistent.
- No credentials exist in the repository.
- Actual execution results are reported honestly.
- Sprint 0 was accepted; QRSH-001 authorized Sprint 1, which is now complete.
- Sprint 2 financial core is present and locally validated; Sprint 3 hardening
  is complete locally. Further product features require a new explicit founder
  approval.

## 9. Decisions required before Sprint 1

1. Approve or replace the proposed product scope.
2. Approve exact brand tokens and typography.
3. Confirm backend choice and data residency.
4. Define the first feature slice and its acceptance criteria.
