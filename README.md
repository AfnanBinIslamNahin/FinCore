# FinCore — Advanced Full-Stack FinTech Sandbox

A portfolio project for demonstrating secure financial API design, ledger accounting, simulated wallets, and merchant payments. **No real funds are moved.**

> Status: **Step 1 implemented**. Frontend landing page + FastAPI health endpoint only. Other modules are planned, NOT working yet.

## Tech stack
- Frontend: Next.js App Router / React / TypeScript / Tailwind CSS
- Backend: FastAPI / Pydantic / SQLAlchemy
- Data: PostgreSQL 17 (Docker Compose for local development)
- Tests: pytest

## Prerequisites
Python 3.11+, Node.js 20.9+ (recommended 22+), npm, Docker Desktop (optional for first health check).

## Quick start on macOS (3 terminals)

**Terminal 1: PostgreSQL**
```bash
cd fincore-starter
docker compose up -d postgres
```

**Terminal 2: FastAPI**
```bash
cd fincore-starter/backend
python3 -m venv .venv
source .venv/bin/activate
python -m pip install -r requirements.txt
cp .env.example .env
uvicorn app.main:app --reload --port 8000
```
- API health: http://localhost:8000/api/v1/health
- API docs: http://localhost:8000/docs
- Run tests from backend dir: `python -m pytest -q`
- At Step 1 the API health endpoint works even without PostgreSQL started. Database connectivity is not asserted by this health endpoint.

**Terminal 3: Next.js**
```bash
cd fincore-starter/frontend
cp .env.example .env.local
npm install
npm run dev
```
Open http://localhost:3000

## Structure
```text
fincore-starter/
├── backend/
│   ├── app/
│   │   ├── api/v1/health.py
│   │   ├── core/config.py
│   │   ├── db/session.py
│   │   └── main.py
│   ├── tests/test_health.py
│   ├── .env.example
│   └── requirements.txt
├── frontend/
│   ├── src/app/page.tsx
│   ├── src/app/layout.tsx
│   ├── src/app/globals.css
│   ├── package.json
│   └── .env.example
├── database/schema.sql
├── docs/REQUIREMENTS.md
├── docs/API_PLAN.md
└── docker-compose.yml
```

## Roadmap
1. **Complete:** initialize monorepo, local environment, health API, starter UI and specs.
2. SQLAlchemy models, migration setup, user registration/login, password hashing, RBAC and tests.
3. Ledger accounts, wallet and simulated funding; balancing invariant + reconciliations.
4. Transaction service with row locking, transfer idempotency, negative balance prevention, rollback and concurrency tests.
5. Merchant checkout, payment request state machine, admin/audit dashboards.
6. Security hardening, rate limits, monitoring, CI/CD and production demo sandbox.

## Security warning
The included Compose credentials are local-only demo credentials. Never reuse them for staging or production. Never run `database/schema.sql` on a production database. Never connect real financial accounts or store real secrets in Git.

## Notes
The SQL file is a **target schema**; Step 1 does not create those tables. Future Alembic migrations will define the deployed schema. A PostgreSQL schema alone cannot guarantee balanced accounting entries, ledger immutability, or serializable transfers: implement and test posting controls in later steps.
