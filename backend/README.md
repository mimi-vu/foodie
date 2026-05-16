# Foodie backend

FastAPI + PostgreSQL + Alembic. Serves the iOS app, the website, and the
ingestion pipeline. Argon2id passwords, JWT access + refresh tokens, Stripe
subscriptions for business accounts.

> Note: this folder used to host the *ingestion-pipeline blueprint* that
> covered Whisper / GPT-4o video → JSON. That document lives at
> [`pipeline-blueprint.md`](./pipeline-blueprint.md). The blueprint stays
> documentation only — the live API in this folder is the auth +
> places + saves + business stack.

---

## One-command run

```bash
cd backend
cp .env.example .env          # generate a JWT secret: openssl rand -hex 64
docker compose up --build
```

That starts Postgres 16, runs Alembic migrations, seeds the same 12 Sydney
places used by the iOS app, and serves the API at `http://localhost:8000`.
OpenAPI docs at `http://localhost:8000/docs`.

If you don't have Docker installed yet:

```bash
brew install --cask docker            # macOS
open -a Docker                        # boot Docker Desktop
```

## Stack

| Concern | Library |
|---|---|
| Web framework | FastAPI 0.115 |
| ORM | SQLAlchemy 2.0 (sync) |
| DB driver | psycopg 3 (`psycopg[binary]`) |
| Migrations | Alembic 1.14 |
| Password hashing | **argon2-cffi** (Argon2id) |
| JWT | PyJWT 2.10 |
| Payments | Stripe 11 (graceful fallback when keys absent) |
| Validation | Pydantic v2 |

## Security model

- Passwords hashed with **Argon2id** — memory-hard, OWASP-recommended.
- Auth via **JWT bearer tokens**, two flavours:
  - **access** — 30 min TTL, sent on every request.
  - **refresh** — 30 day TTL, only sent to `/v1/auth/refresh`.
- `typ` field on each JWT prevents accidentally using a refresh token where an access token is expected.
- Email enumeration prevented — wrong email and wrong password return the same `401 Invalid email or password`.
- All input validated with Pydantic.
- SQL injection impossible — every query goes through SQLAlchemy ORM.
- CORS limited to `CORS_ORIGINS` (configurable).
- Stripe webhook signature verified before any DB write.
- No secrets in code — everything via env vars.

## API surface

```
POST   /v1/auth/signup                   create consumer account, returns tokens
POST   /v1/auth/login                    email/password → tokens
POST   /v1/auth/refresh                  refresh_token  → new tokens
GET    /v1/auth/me                       current user (auth required)

GET    /v1/places                        list / search (no auth required)
GET    /v1/places/{id}                   detail        (no auth required)

POST   /v1/places/{id}/save              save a place  (auth required)
DELETE /v1/places/{id}/save              unsave        (auth required)
GET    /v1/me/saves                      saved places  (auth required)
GET    /v1/me/saves/ids                  saved place ids only (auth required)

POST   /v1/business/signup               create business account
GET    /v1/business/me                   business profile + subscription
PATCH  /v1/business/me                   update profile
POST   /v1/business/claim                claim a place by id
POST   /v1/business/subscribe            create Stripe Checkout, returns URL
POST   /v1/business/portal               Stripe customer portal URL

POST   /v1/webhooks/stripe               subscription lifecycle events

GET    /health                           liveness probe
```

## File layout

```
backend/
├── docker-compose.yml          ← postgres + api, one command
├── Dockerfile
├── requirements.txt
├── alembic.ini
├── .env.example
├── seed.py                     ← idempotent load of mock_places.json
├── seed_data/
│   └── mock_places.json        ← copy of Foodie/Resources/mock_places.json
├── alembic/
│   ├── env.py
│   ├── script.py.mako
│   └── versions/
│       └── 0001_initial.py
└── app/
    ├── main.py                 ← FastAPI app, CORS, routers
    ├── config.py               ← pydantic-settings, env loaded
    ├── db.py                   ← SQLAlchemy engine + sessionmaker
    ├── security.py             ← Argon2 hashing, JWT issue/decode
    ├── deps.py                 ← current_user, current_business_user
    ├── models/                 ← SQLAlchemy models
    ├── schemas/                ← Pydantic schemas (iOS-compatible JSON)
    ├── routes/                 ← auth, places, saves, business, stripe_webhook
    └── services/
        └── stripe_service.py   ← Stripe wrapper w/ mock fallback
```

## Stripe (optional)

Without keys configured, the `subscribe` flow runs in **mock mode**: it
immediately marks the subscription as `active`, applies the plan, and returns
a fake success URL. Perfect for demos.

To use real Stripe (test mode is fine):

1. Create an account at <https://dashboard.stripe.com>.
2. In **Products**, create two products: "Featured" and "Spotlight" with
   monthly recurring prices ($49 and $149 by default). Copy each price's ID.
3. `cp .env.example .env` and paste:
   ```
   STRIPE_API_KEY=sk_test_...
   STRIPE_PRICE_FEATURED=price_...
   STRIPE_PRICE_SPOTLIGHT=price_...
   ```
4. For local webhook testing:
   ```bash
   brew install stripe/stripe-cli/stripe
   stripe login
   stripe listen --forward-to localhost:8000/v1/webhooks/stripe
   ```
   The CLI prints a `whsec_…` — paste that into `STRIPE_WEBHOOK_SECRET`.
5. `docker compose restart api`.

## Re-running migrations / re-seeding

```bash
docker compose exec api alembic upgrade head
docker compose exec api python seed.py
```

The seed script is idempotent — places that already exist are skipped.

## Tests

Skipped for v1 to keep scope tight. The standard FastAPI testing pattern
(httpx + a SQLite override for the engine, or a separate `foodie_test` db)
slots in cleanly under `tests/`.
