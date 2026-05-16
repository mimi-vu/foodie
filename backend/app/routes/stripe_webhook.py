"""Stripe webhook — handles subscription lifecycle events from real Stripe."""
from __future__ import annotations

import logging
from datetime import datetime, timezone

from fastapi import APIRouter, Depends, Header, HTTPException, Request, status
from sqlalchemy import select
from sqlalchemy.orm import Session

from ..config import get_settings
from ..db import get_db
from ..models import BusinessProfile, FeaturedListing
from ..routes.business import _apply_subscription
from ..services import stripe_service

log = logging.getLogger("stripe_webhook")
settings = get_settings()
router = APIRouter(prefix="/v1/webhooks", tags=["webhooks"])


@router.post("/stripe", status_code=200)
async def stripe_webhook(
    request: Request,
    stripe_signature: str = Header(default="", alias="Stripe-Signature"),
    db: Session = Depends(get_db),
):
    if not settings.stripe_enabled:
        # Webhook disabled — we apply the subscription server-side on /subscribe.
        return {"ok": True, "mock": True}

    payload = await request.body()
    try:
        event = stripe_service.verify_webhook(payload, stripe_signature)
    except Exception as exc:  # noqa: BLE001
        log.warning("Bad Stripe webhook signature: %s", exc)
        raise HTTPException(status_code=400, detail="Bad signature")

    event_type = event["type"]
    data = event["data"]["object"]
    log.info("Stripe webhook: %s", event_type)

    if event_type == "checkout.session.completed":
        user_id = (data.get("metadata") or {}).get("foodie_user_id")
        plan = (data.get("metadata") or {}).get("plan", "featured")
        if user_id:
            profile = db.get(BusinessProfile, user_id)
            if profile is not None:
                profile.stripe_subscription_id = data.get("subscription")
                if not profile.stripe_customer_id:
                    profile.stripe_customer_id = data.get("customer")
                _apply_subscription(db, profile, plan)

    elif event_type in ("customer.subscription.updated", "customer.subscription.created"):
        sub_id = data.get("id")
        status_str = data.get("status")
        current_period_end = data.get("current_period_end")
        prices = (data.get("items", {}).get("data") or [{}])[0].get("price", {})
        plan_name = "featured"
        if prices.get("id") == settings.stripe_price_spotlight:
            plan_name = "spotlight"

        profile = db.execute(
            select(BusinessProfile).where(BusinessProfile.stripe_subscription_id == sub_id)
        ).scalar_one_or_none()
        if profile is not None:
            profile.plan = plan_name if status_str == "active" else profile.plan
            profile.subscription_status = status_str or profile.subscription_status
            if current_period_end:
                profile.current_period_end = datetime.fromtimestamp(
                    current_period_end, tz=timezone.utc
                )
            if profile.claimed_place_id and status_str == "active":
                _apply_subscription(db, profile, plan_name)
            db.commit()

    elif event_type == "customer.subscription.deleted":
        sub_id = data.get("id")
        profile = db.execute(
            select(BusinessProfile).where(BusinessProfile.stripe_subscription_id == sub_id)
        ).scalar_one_or_none()
        if profile is not None:
            profile.plan = "listed"
            profile.subscription_status = "canceled"
            if profile.claimed_place_id:
                listing = db.get(FeaturedListing, profile.claimed_place_id)
                if listing is not None:
                    db.delete(listing)
            db.commit()

    return {"ok": True}
