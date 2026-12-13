# Supabase migration templates

These files are **version-controlled SQL proposals**. They have **not** been
applied to any Supabase project or PostgreSQL database. No project, branch,
bucket, or credential was created.

- `0001_foundation_schema.sql` — non-financial foundation tables and RLS
  policies for `profiles` and `qr_items`.
- Financial tables, money columns, payment data, and payout logic are
  intentionally absent. See `docs/FINANCIAL_RULES.md`.

A future sprint may apply these migrations only after explicit approval and
with a real environment configuration. Never paste a service-role key or
database password into this repository.
