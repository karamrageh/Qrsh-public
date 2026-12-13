# QRSH Financial Rules

## Current status (2026-12-05)

The local offline-first financial core is **implemented and locally validated**:

- Integer minor-unit money (`Money`), explicit `Currency`, and a derived ledger
  (`FinanceLedger`) with no mutable balance column.
- Drift SQLite persistence (`AppDatabase`, schema v2) and `FinanceService`.
- Six operations (income, expense, fee, transfer, borrowing, repayment) plus
  account creation, with an optional idempotency key on writes.
- Paired operations (transfer, borrowing, repayment) are stored as two rows in
  one group and deleted as one atomic group.
- Demo data is presentational only and never written to the real database.

Server-authoritative balances, cloud sync, authentication, multi-currency
conversion, regulatory/tax handling, and append-only compensating entries are
**not implemented**. They remain `PROPOSAL` and require explicit approval.

## Proposed invariants — status

1. Money is represented in integer minor units, never as binary floating point.
   — **Implemented.**
2. Currency is explicit on every monetary value; amounts are never assumed to
   be a single currency. — **Partially implemented:** the model carries a
   currency, but the current use cases write `EGP` and aggregation rejects
   mixed currencies rather than converting them.
3. The server is authoritative for balances, prices, transaction states, and
   eligibility. — **Not implemented** (offline-first local derivation only).
4. Ledger entries are append-only. Corrections are compensating entries, not
   edits or deletes. — **Not implemented;** the current UI edits notes and
   deletes transactions/groups.
5. Every money-moving request carries an idempotency key; retries must not
   create duplicate effects. — **Partially implemented:** the data model and
   repository support keys, but the UI does not yet supply them.
6. A transaction has one deterministic terminal state transition path and an
   audit record with actor, timestamp, and reason. — **Not implemented.**
7. Client-supplied amounts, discounts, or status flags are never trusted. —
   **Not applicable yet** (no server-side validation).
8. Refunds and payouts require server-side validation and explicit approval
   according to the future approved policy. — **Not implemented.**
9. Sensitive financial data is never written to logs or analytics by default.
   — **Followed by convention;** no analytics SDK is connected.
10. Rounding rules, tax handling, and fee allocation must be specified and
    approved before implementation. — **Not implemented.**

## Explicitly forbidden without separate approval now

- Adding a payment SDK or gateway.
- Changing the Drift schema or adding migrations.
- Connecting paid services or cloud resources.
- Creating production resources of any kind.
- Reintroducing the `total balance` label for net worth or liquid funds.

## Approval needed before implementation

- Product definition of money flows.
- Jurisdictions, currencies, tax and fee rules.
- Regulatory/compliance model.
- Ledger chart of accounts and reconciliation process.
- Audit retention requirements.
