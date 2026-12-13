# QRSH Vision

Status: Sprint 3 (Financial Core Hardening) complete locally on 2026-12-05.
This document records what is known and clearly labels what is not yet approved.

## Known direction

- QRSH is a Flutter-based product.
- The approved visual direction is **blue-based**.
- A local offline-first financial core is implemented (Drift persistence,
  ledger, six operations, live screens) and was hardened in `QRSH-SPRINT-003`.
  Cloud sync, authentication, QR workflows, budgets, real goals, analytics and
  production signing remain future work.
- The project must be built incrementally with explicit sprint approval gates.

## Problem statement — PROPOSAL

People and small merchants need a simple, trustworthy way to create, share,
and act on QR codes without stitching together unrelated tools. QRSH aims to
make the QR interaction the entry point to a coherent experience rather than a
one-off image.

## Product promise — PROPOSAL

> Turn a QR code into a reliable, secure, and understandable action for both
> the person scanning and the person sharing it.

## Target users — PROPOSAL

| User | Need |
| --- | --- |
| Consumer | Scan and understand a QR code before acting on it. |
| Small merchant | Create and manage QR codes for their business. |
| Operator | Maintain trust, auditability, and safety of the system. |

## Product principles

1. **Trust before convenience.** Unclear or risky actions must be explained.
2. **Server-authoritative money movement — PROPOSAL.** The client never
   decides balances or transaction outcomes.
3. **One source of design truth.** Blue design tokens live in one place.
4. **Small, verifiable increments.** Each sprint ends with real execution
   evidence.
5. **No silent scope growth.** Unapproved ideas are marked `PROPOSAL`.

## Non-goals for Sprint 0

- No QR generation/scanning implementation.
- No accounts, catalogue, checkout, wallet, or ledger.
- No backend, database, storage bucket, or edge function creation.
- No payment gateway or paid third-party service.
- No release/signing configuration.

## Open questions requiring approval

- Exact product definition of “QRSH” and the primary user journey.
- Whether the product is consumer-facing, merchant-facing, or both.
- Approved brand hex values and typography.
- Whether Supabase is the approved backend for later sprints.
- The financial scope and regulatory model for later sprints.
