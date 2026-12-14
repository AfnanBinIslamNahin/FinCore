# FinCore API Plan (not implemented except health)

All APIs are prefixed `/api/v1`.

| Method | Path | Role | Description |
|---|---|---|---|
| GET | /health | Public | Implemented in Step 1 |
| POST | /auth/register | Public | Register user |
| POST | /auth/login | Public | Login |
| POST | /auth/refresh | Authenticated session | Rotate refresh token |
| POST | /auth/logout | Authenticated session | Revoke refresh token |
| GET | /me | USER/MERCHANT/ADMIN | Current profile |
| GET | /wallets/me | USER | Own wallet and available balance |
| POST | /wallets/topups | USER | Request simulated top-up (controlled sandbox path) |
| POST | /transfers | USER | Transfer with Idempotency-Key header |
| GET | /transactions | USER | Own paginated transaction list |
| GET | /transactions/{id} | Owner/ADMIN | Transaction receipt |
| POST | /merchants/payment-requests | MERCHANT | Create pending request |
| GET | /merchants/payment-requests | MERCHANT | List owned requests |
| POST | /payments | USER | Pay merchant request with idempotency |
| POST | /transactions/{id}/reversals | ADMIN | Authorized compensating reversal |
| GET | /admin/transactions | ADMIN | Monitor and filter |
| GET | /admin/audit-logs | ADMIN | Audited access |
| GET | /admin/reconciliation | ADMIN | Ledger consistency report |

Expected mutation errors: 400 invalid input, 401 unauthenticated, 403 forbidden, 404 inaccessible record, 409 conflicting state/replay payload, 422 invalid schema, 429 rate limit.
