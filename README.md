# Foodie — the trendy-restaurant platform

A three-piece, end-to-end product for surfacing the cafés and restaurants going
viral on TikTok, Instagram Reels and YouTube Shorts in your city — and giving
those venues a way to claim and monetise their visibility.

| Layer | Path | What it is |
|---|---|---|
| **iOS app** | [`Foodie/`](./Foodie) | SwiftUI 17 app: map + draggable sheet + carousels + reels + accounts + saves. |
| **Web app** | [`web/`](./web) | Next.js 14 site: editorial home, search, place pages, consumer auth, business onboarding & Stripe. |
| **Backend** | [`backend/`](./backend) | FastAPI + Postgres: auth (Argon2 + JWT), places, saves, business profiles, Stripe webhooks. |

The whole platform demos cleanly with **one command per layer** and stays
functional even when no backend / Stripe / real API keys are configured —
so you (or a reviewer) can poke at it without setup.

---

## Quick start (60 seconds, zero infra)

In three terminals:

```bash
# 1. iOS app — Sydney map with ~12 curated viral spots
cd /Users/mimivu/foodie
xcodegen generate && open Foodie.xcodeproj   # ⌘R in Xcode (iPhone 17 simulator)

# 2. Web app — same data, web edition + business onboarding
cd /Users/mimivu/foodie/web
npm install && npm run dev                    # http://localhost:3000

# 3. (optional) Backend — real Postgres + auth + Stripe
cd /Users/mimivu/foodie/backend
docker compose up                             # http://localhost:8000/docs
```

When the backend is **not** running, the iOS app and web app both fall back to
a local in-memory mock so the demo never looks broken. As soon as you start
the backend (and point the clients at it), real auth, real saves and real
business signups kick in — same UI, same code paths.

---

## What's in the box

### 1. iOS — `Foodie/`

- **Discovery** — full-screen MapKit map of Sydney with monochrome price-pins,
  Airbnb-style draggable bottom sheet, Uber-Eats-style horizontal carousels
  (Trending, Most filmed, Quick bites, Date night).
- **Search** — full-screen modal that matches local places + creator reels and
  deep-links the same query into TikTok, Instagram, YouTube Shorts and Google.
- **Filter** — single capsule UI containing the search field on the left and
  a slider button on the right with an active-filter count badge. The full
  filter sheet handles cuisine, price tier and trend-score.
- **Auth + saves** *(new)* — sign up / log in (Argon2 + JWT under the hood),
  fillable heart on every place card, dedicated **Saved** screen, **Account**
  view. Tokens are kept in the iOS Keychain.
- **Offline mode** — if no `FOODIE_BACKEND_URL` is set, the same UI works with
  in-memory accounts and per-user-local saves persisted in `UserDefaults`.

Run with a real backend:
```bash
# Edit Scheme → Run → Arguments → Environment Variables:
FOODIE_BACKEND_URL = http://localhost:8000
```

### 2. Web — `web/` (Next.js 14)

Editorial design (Fraunces display + Inter body, cream/black palette, accent
red, generous whitespace). Server components for SEO, client components for
interactive bits.

| Route | Purpose |
|---|---|
| `/` | Hero, hero tiles, four trending carousels, business CTA |
| `/search?q=…` | Local results + reels + deep-links to TikTok/Reels/Shorts/Google |
| `/place/[id]` | Hero, summary, reels grid, dishes table, info sidebar |
| `/login` / `/signup` | Consumer auth (httpOnly cookies via BFF route handlers) |
| `/saved` | Per-user library (auth-gated, redirects to `/login`) |
| `/account` | Profile + sign out |
| `/business` | Marketing landing for restaurants — pricing, FAQ |
| `/business/signup` | Create a business account (claim is free) |
| `/business/login` | Business sign-in (uses same `/v1/auth/login`) |
| `/business/dashboard` | Claim a venue + Stripe-backed subscription tiers |

Auth is enforced server-side; the **only** way to call the FastAPI backend
from the browser is via `/api/*` BFF route handlers, which forward an
`Authorization` header read from an `httpOnly` cookie. The browser never sees
the JWT.

A built-in fallback in `web/lib/api.ts` serves curated mock data from
`mock_places.json` when the backend is unreachable, so the home page is always
populated.

### 3. Backend — `backend/` (FastAPI + Postgres)

- **Auth**: Argon2id password hashing, JWT access + refresh tokens, separate
  consumer / business account types.
- **Places**: full CRUD-shaped reads matching the iOS `Place` model byte-for-
  byte — meaning the same JSON works for iOS, web, and the seed fixture.
- **Saves**: per-user place library (`/v1/places/{id}/save`, `/v1/me/saves`).
- **Business**: signup, claim a place, subscribe to `featured` / `spotlight`
  tier via Stripe Checkout.
- **Stripe**: real Checkout session creation when keys are present,
  deterministic mock fallback when they're not (so the demo flow completes).
- **Migrations**: Alembic, with a `seed.py` that imports `mock_places.json`
  into Postgres so a fresh `docker compose up` lands on a fully populated DB.

Full docs in [`backend/README.md`](./backend/README.md). The original AI
ingestion pipeline blueprint (Whisper → GPT-4o vision → Google Places →
Postgres) lives in [`backend/pipeline-blueprint.md`](./backend/pipeline-blueprint.md).

---

## Honest architecture notes (the parts that aren't magic)

There are five hard problems hiding in this product. None of them are *hard*
for the iOS / web layer — they all live in the data ingestion pipeline:

1. **Getting the videos legally** — TikTok Research API (free for
   academics/non-profits, requires application), Instagram Graph API (only
   for accounts you manage), or, recommended for v1, **user-submitted URLs**
   + the public oEmbed endpoints. Scraping (Apify, Bright Data) works
   technically but lives in legal grey area.
2. **Extracting structure from a video** — `yt-dlp` → `ffmpeg` →
   Whisper (transcript) + GPT-4o vision (frames) + GPT-4o (summarise to
   JSON). Costs ~$0.01–0.03 per 30 s clip at current OpenAI list prices.
3. **Resolving to a real venue** — Google Places `Text Search` →
   `Place Details`, deduped on `google_place_id`.
4. **Storing & ranking** — Postgres schema + a `trend_score` that decays
   over time (`Σ log(views) · exp(-age_days/14)`). Already wired in the
   backend models.
5. **Serving** — the REST shape the iOS app expects already lives at
   `/v1/places` and `/v1/places/{id}`.

The **app and the website are 100% real**. The ingestion pipeline is
documented in `backend/pipeline-blueprint.md` and ready to be implemented
behind the existing schema. The seed dataset is curated by hand for now,
which is also exactly how Yelp, Eater and The Infatuation started.

---

## Security model

Authentication uses production patterns even in the demo:

- **Argon2id** for password hashing (not bcrypt, not PBKDF2). Tuned per the
  OWASP 2023 cheatsheet.
- **JWT** with separate `access` (30-min) and `refresh` (30-day) tokens, each
  bearing a `type` claim and signed independently.
- iOS keeps tokens in **Keychain** (`kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly`).
- Web keeps tokens in **`httpOnly`, `SameSite=Lax`** cookies set by Next.js
  BFF routes. The browser never reads the JWT directly.
- Stripe webhook signatures are verified when secrets are configured.
- Login responses are identical for "wrong password" and "no such user" to
  prevent email enumeration.

---

## Project layout

```
foodie/
├── README.md                     ← you are here
├── project.yml                   ← XcodeGen spec
├── Foodie/                       ← iOS app (SwiftUI)
│   ├── FoodieApp.swift
│   ├── ContentView.swift
│   ├── Models/                   ← Place, Reel, Dish, Cuisine, User
│   ├── ViewModels/               ← PlacesViewModel, AuthStore, SavedStore
│   ├── Services/                 ← PlacesService, AuthService, Keychain, BackendConfig
│   ├── Views/                    ← Map, BottomSheet, Detail, Search, Auth, Account, Saved
│   ├── Components/               ← PricePinView, HeartButton, AsyncImageWithPlaceholder
│   └── Resources/mock_places.json
├── web/                          ← Next.js 14 web app
│   ├── app/                      ← /, /search, /place/[id], /login, /signup, /saved,
│   │                             ←   /account, /business, /business/*, /api/*
│   ├── components/               ← Navbar, Footer, PlaceCard, SearchBar, SaveButton, …
│   ├── lib/                      ← api (BFF helper), auth (cookies), types, mock fallback
│   └── tailwind.config.ts        ← editorial palette + Fraunces/Inter
└── backend/                      ← FastAPI + Postgres
    ├── docker-compose.yml
    ├── app/
    │   ├── main.py
    │   ├── config.py / db.py / security.py / deps.py
    │   ├── models/               ← User, BusinessProfile, Place, Reel, Dish, SavedPlace, FeaturedListing
    │   ├── schemas/              ← Pydantic models matching the iOS JSON shape
    │   ├── routes/               ← auth, places, saves, business, stripe_webhook
    │   └── services/stripe_service.py  ← real + mock fallback
    ├── alembic/versions/         ← initial migration
    ├── seed.py                   ← loads mock_places.json into Postgres
    └── pipeline-blueprint.md     ← Whisper → GPT-4o → Postgres ingestion design
```

---

## Roadmap

**Shippable today (this repo):** iOS map + carousels + auth + saves; web home + search + business onboarding + Stripe; Postgres-backed API.

**Next 2 weeks:** real reel embedding via `WKWebView` (oEmbed iframes), TikTok Research API application, business email-verification flow, push notifications for newly-trending places near you.

**Next 2 months:** the AI ingestion pipeline goes live (`backend/pipeline-blueprint.md`); first business pilot in one neighbourhood; review/inspector dashboard for the seed data flow.
