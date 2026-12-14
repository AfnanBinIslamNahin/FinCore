# FinCore Requirements (Advanced)

## Scope
A portfolio-grade simulated BDT wallet and merchant payment platform. No real-money movement, bank integrations or regulatory approval are implied.

## Roles
- USER: manage own profile, wallet, transfers and history.
- MERCHANT: create payment requests and view own merchant payments.
- ADMIN: approved staff actions, audit logs, account suspension and operational reports.

## Functional requirements
- FR-01 register, sign in, sign out, refresh session; email uniqueness and verification before financial features.
- FR-02 hashed password, hashed transaction PIN, login rate limiting, short-lived access tokens and revocable refresh sessions.
- FR-03 RBAC and ownership checks on every record-level API.
- FR-04 one active BDT consumer wallet per user; suspension and freeze support.
- FR-05 simulated top-up initiated by trusted sandbox system action only, never unrestricted balance editing.
- FR-06 internal wallet transfer with sufficient balance, minimum/maximum transaction limits and optional fee.
- FR-07 immutable balanced ledger with transaction-level atomicity and reconciliation; cached wallet balance only if consistent with ledger.
- FR-08 replay-safe POST requests with scoped idempotency key, payload hash and stored response.
- FR-09 merchant onboarding with ADMIN approval; merchant payment requests with expiry and status machine.
- FR-10 user payment to merchant and simulated merchant settlement.
- FR-11 history pagination, filters, receipts and statements.
- FR-12 reversals as new compensating entries; do not delete posted ledger entries.
- FR-13 admin activity audits and account access logs; do not log secrets.
- FR-14 transaction monitoring and configurable rule-based risk flags (not ML in Advanced scope).
- FR-15 CSV and PDF reports, OpenAPI docs and a public sandbox demo.

## Critical business invariants
- Store all values in integer poisha (1 BDT = 100 poisha); currency = BDT.
- Balance cannot fall below zero for consumer spendable accounts.
- Every posted journal transaction has at least two entries and debit totals equal credit totals.
- Financial posting happens inside one DB transaction; lock relevant accounts in deterministic order.
- Idempotency keys unique per actor and endpoint within specified retention window; changed payload returns 409.
- Only the owner or explicitly privileged admin can read a wallet/transaction.
- PENDING -> POSTED or FAILED (never POSTED -> PENDING); reversal creates separate journal.
- API should not allow client to decide sender account, fee, or privileged role without server validation.

## Non-functional requirements
- Security: OWASP API authorization, TLS in deployment, secrets in environment, rate limit, validation and audit logs.
- Consistency: no partial transfer on crash, timeout or two concurrent withdrawal requests.
- Reliability: automated tests for success, insufficient funds, replay, concurrency, rollback, access control and reconciliation.
- Usability: responsive screens and clear error feedback.
- Observability: structured logs, request IDs, health checks and metrics (no sensitive data).
- Performance: define and measure a realistic target under load rather than claim untested throughput.

## In scope for Step 1
- Version-controlled monorepo; frontend scaffold; backend scaffold; health endpoint; local PostgreSQL service; design documentation.

## Out of scope for Step 1
- Working authentication, wallet, ledger, transactions or merchant APIs. They are designed, not implemented.
