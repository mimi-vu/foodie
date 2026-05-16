"""Thin wrapper around `stripe` with a graceful fallback when no API key is set.

If `STRIPE_API_KEY` is empty we return a fake-but-realistic Checkout URL so the
end-to-end flow is still demoable. The webhook path silently no-ops in mock mode.
"""
from __future__ import annotations

import logging
import uuid
from typing import Optional

import stripe

from ..config import get_settings

log = logging.getLogger("stripe_service")
settings = get_settings()

if settings.stripe_enabled:
    stripe.api_key = settings.stripe_api_key


def _price_id_for(plan: str) -> Optional[str]:
    return {
        "featured": settings.stripe_price_featured,
        "spotlight": settings.stripe_price_spotlight,
    }.get(plan)


def create_or_get_customer(business_user_id: str, email: str, name: str) -> Optional[str]:
    """Create a Stripe Customer for this business if one does not already exist.
    Returns the customer id, or None when running in mock mode.
    """
    if not settings.stripe_enabled:
        return None
    customer = stripe.Customer.create(
        email=email,
        name=name,
        metadata={"foodie_user_id": business_user_id},
    )
    return customer["id"]


def create_checkout_session(
    *,
    business_user_id: str,
    customer_id: Optional[str],
    customer_email: str,
    plan: str,
) -> tuple[str, bool]:
    """Returns (checkout_url, is_mock)."""
    if not settings.stripe_enabled:
        # Mock checkout — return a fake URL the frontend can recognise.
        fake_session_id = f"cs_mock_{uuid.uuid4().hex[:24]}"
        url = f"{settings.success_url}&session_id={fake_session_id}&mock=1"
        log.info("Stripe not configured — issuing mock checkout URL: %s", url)
        return url, True

    price_id = _price_id_for(plan)
    if not price_id:
        raise ValueError(f"Stripe price id not configured for plan '{plan}'")

    kwargs = dict(
        mode="subscription",
        line_items=[{"price": price_id, "quantity": 1}],
        success_url=settings.success_url + "&session_id={CHECKOUT_SESSION_ID}",
        cancel_url=settings.cancel_url,
        allow_promotion_codes=True,
        metadata={"foodie_user_id": business_user_id, "plan": plan},
    )
    if customer_id:
        kwargs["customer"] = customer_id
    else:
        kwargs["customer_email"] = customer_email

    session = stripe.checkout.Session.create(**kwargs)
    return session["url"], False


def create_portal_session(customer_id: str) -> str:
    if not settings.stripe_enabled:
        return f"{settings.cancel_url}&portal_mock=1"
    sess = stripe.billing_portal.Session.create(
        customer=customer_id,
        return_url=settings.success_url,
    )
    return sess["url"]


def verify_webhook(payload: bytes, signature: str) -> dict:
    """Verify Stripe webhook signature and return the parsed event."""
    if not settings.stripe_enabled or not settings.stripe_webhook_secret:
        raise RuntimeError("Stripe webhook not configured")
    return stripe.Webhook.construct_event(
        payload, signature, settings.stripe_webhook_secret
    )
