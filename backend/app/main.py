"""FastAPI app entrypoint."""
from __future__ import annotations

import logging

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from .config import get_settings
from .routes import auth, business, places, saves, stripe_webhook

logging.basicConfig(level=logging.INFO)
settings = get_settings()

app = FastAPI(
    title="Foodie API",
    description="Auth, places, saved likes, and business subscriptions for the Foodie product.",
    version="0.1.0",
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=settings.cors_origins,
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

app.include_router(auth.router)
app.include_router(places.router)
app.include_router(saves.router)
app.include_router(business.router)
app.include_router(stripe_webhook.router)


@app.get("/health", tags=["meta"])
def health() -> dict:
    return {"ok": True, "service": "foodie-api", "stripe_enabled": settings.stripe_enabled}


@app.get("/", tags=["meta"])
def root() -> dict:
    return {
        "name": "Foodie API",
        "docs": "/docs",
        "health": "/health",
    }
