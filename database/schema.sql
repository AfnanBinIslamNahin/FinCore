-- FinCore target schema (DESIGN ONLY; not applied during Step 1)
-- Use reviewed Alembic migrations for implementation, not ad hoc schema changes.
CREATE EXTENSION IF NOT EXISTS pgcrypto;

CREATE TABLE users (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  email varchar(254) NOT NULL UNIQUE,
  full_name varchar(160) NOT NULL,
  password_hash text NOT NULL,
  pin_hash text,
  role varchar(16) NOT NULL DEFAULT 'USER' CHECK(role IN ('USER','MERCHANT','ADMIN')),
  status varchar(16) NOT NULL DEFAULT 'ACTIVE' CHECK(status IN ('ACTIVE','SUSPENDED')),
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);
CREATE UNIQUE INDEX users_email_lower_unique ON users(lower(email));

CREATE TABLE wallets (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES users(id),
  currency char(3) NOT NULL DEFAULT 'BDT' CHECK(currency='BDT'),
  status varchar(16) NOT NULL DEFAULT 'ACTIVE' CHECK(status IN ('ACTIVE','FROZEN','CLOSED')),
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE(user_id,currency)
);

CREATE TABLE ledger_accounts (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  wallet_id uuid REFERENCES wallets(id),
  account_code varchar(80) NOT NULL UNIQUE,
  account_type varchar(20) NOT NULL CHECK(account_type IN ('ASSET','LIABILITY','REVENUE','EXPENSE','EQUITY')),
  currency char(3) NOT NULL DEFAULT 'BDT' CHECK(currency='BDT'),
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE merchants (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  owner_user_id uuid NOT NULL REFERENCES users(id),
  business_name varchar(160) NOT NULL,
  status varchar(16) NOT NULL DEFAULT 'PENDING' CHECK(status IN ('PENDING','APPROVED','SUSPENDED')),
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE payment_requests (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  merchant_id uuid NOT NULL REFERENCES merchants(id),
  reference varchar(100) NOT NULL UNIQUE,
  amount_poisha bigint NOT NULL CHECK(amount_poisha > 0),
  currency char(3) NOT NULL DEFAULT 'BDT' CHECK(currency='BDT'),
  status varchar(16) NOT NULL DEFAULT 'PENDING' CHECK(status IN ('PENDING','PAID','EXPIRED','CANCELLED')),
  expires_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE transactions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  initiated_by uuid NOT NULL REFERENCES users(id),
  from_wallet_id uuid REFERENCES wallets(id),
  to_wallet_id uuid REFERENCES wallets(id),
  payment_request_id uuid REFERENCES payment_requests(id),
  reversal_of uuid UNIQUE REFERENCES transactions(id),
  transaction_type varchar(20) NOT NULL CHECK(transaction_type IN ('TOPUP','TRANSFER','PAYMENT','REVERSAL','SETTLEMENT')),
  status varchar(16) NOT NULL DEFAULT 'PENDING' CHECK(status IN ('PENDING','POSTED','FAILED')),
  amount_poisha bigint NOT NULL CHECK(amount_poisha > 0),
  fee_poisha bigint NOT NULL DEFAULT 0 CHECK(fee_poisha >= 0),
  currency char(3) NOT NULL DEFAULT 'BDT' CHECK(currency='BDT'),
  reference varchar(100) NOT NULL UNIQUE,
  created_at timestamptz NOT NULL DEFAULT now(),
  posted_at timestamptz,
  CHECK(from_wallet_id IS DISTINCT FROM to_wallet_id),
  CHECK((status = 'POSTED' AND posted_at IS NOT NULL) OR (status <> 'POSTED' AND posted_at IS NULL))
);
CREATE INDEX transactions_sender_created_idx ON transactions(from_wallet_id,created_at DESC);
CREATE INDEX transactions_recipient_created_idx ON transactions(to_wallet_id,created_at DESC);

CREATE TABLE ledger_entries (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  transaction_id uuid NOT NULL REFERENCES transactions(id),
  account_id uuid NOT NULL REFERENCES ledger_accounts(id),
  side varchar(6) NOT NULL CHECK(side IN ('DEBIT','CREDIT')),
  amount_poisha bigint NOT NULL CHECK(amount_poisha > 0),
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX ledger_entries_transaction_idx ON ledger_entries(transaction_id);
CREATE INDEX ledger_entries_account_idx ON ledger_entries(account_id);
-- Note: balanced debit/credit totals are a CROSS-ROW invariant.
-- Implement using a DB constraint trigger or restricted posting procedure in later phases.
-- This schema alone DOES NOT enforce journal balancing or immutability.

CREATE TABLE idempotency_records (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  actor_user_id uuid NOT NULL REFERENCES users(id),
  endpoint varchar(180) NOT NULL,
  idempotency_key varchar(128) NOT NULL,
  request_hash char(64) NOT NULL,
  response_status integer,
  response_json jsonb,
  transaction_id uuid REFERENCES transactions(id),
  created_at timestamptz NOT NULL DEFAULT now(),
  expires_at timestamptz NOT NULL,
  UNIQUE(actor_user_id,endpoint,idempotency_key)
);

CREATE TABLE refresh_tokens (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES users(id),
  token_hash text NOT NULL UNIQUE,
  expires_at timestamptz NOT NULL,
  revoked_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE audit_logs (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  actor_user_id uuid REFERENCES users(id),
  action varchar(100) NOT NULL,
  resource_type varchar(80),
  resource_id uuid,
  details jsonb NOT NULL DEFAULT '{}'::jsonb,
  request_id varchar(100),
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX audit_logs_created_idx ON audit_logs(created_at DESC);
