"""Business account endpoints — signup, profile, claim a place, subscribe."""
from __future__ import annotations

from datetime import datetime, timedelta, timezone

from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy import select
from sqlalchemy.exc import IntegrityError
from sqlalchemy.orm import Session

from ..db import get_db
from ..deps import current_business_user
from ..models import BusinessProfile, FeaturedListing, Place, User
from ..schemas import (
    BusinessProfileOut,
    BusinessSignupRequest,
    BusinessUpdate,
    CheckoutSessionOut,
    ClaimRequest,
    SubscribeRequest,
    TokenResponse,
)
from ..security import (
    create_access_token,
    create_refresh_token,
    hash_password,
)
from ..services import stripe_service
from ..config import get_settings

settings = get_settings()
router = APIRouter(prefix="/v1/business", tags=["business"])


@router.post("/signup", response_model=TokenResponse, status_code=201)
def business_signup(payload: BusinessSignupRequest, db: Session = Depends(get_db)):
    user = User(
        email=payload.email.lower(),
        password_hash=hash_password(payload.password),
        display_name=payload.display_name,
        account_type="business",
    )
    db.add(user)
    try:
        db.flush()
    except IntegrityError:
        db.rollback()
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail="An account with that email already exists.",
        )

    profile = BusinessProfile(
        user_id=user.id,
        business_name=payload.business_name,
        contact_email=payload.email.lower(),
        contact_phone=payload.contact_phone,
        website=payload.website,
        plan="listed",
        subscription_status="none",
    )
    db.add(profile)
    db.commit()
    db.refresh(user)

    return TokenResponse(
        access_token=create_access_token(user.id),
        refresh_token=create_refresh_token(user.id),
        expires_in=settings.access_token_ttl_minutes * 60,
    )


@router.get("/me", response_model=BusinessProfileOut)
def business_me(
    db: Session = Depends(get_db),
    user: User = Depends(current_business_user),
) -> BusinessProfile:
    profile = db.get(BusinessProfile, user.id)
    if profile is None:
        raise HTTPException(status_code=404, detail="Business profile not found")
    return profile


@router.patch("/me", response_model=BusinessProfileOut)
def business_update(
    payload: BusinessUpdate,
    db: Session = Depends(get_db),
    user: User = Depends(current_business_user),
) -> BusinessProfile:
    profile = db.get(BusinessProfile, user.id)
    if profile is None:
        raise HTTPException(status_code=404, detail="Business profile not found")
    data = payload.model_dump(exclude_unset=True)
    for k, v in data.items():
        setattr(profile, k, v)
    db.commit()
    db.refresh(profile)
    return profile


@router.post("/claim", response_model=BusinessProfileOut)
def claim_place(
    payload: ClaimRequest,
    db: Session = Depends(get_db),
    user: User = Depends(current_business_user),
) -> BusinessProfile:
    place = db.get(Place, payload.place_id)
    if place is None:
        raise HTTPException(status_code=404, detail="Place not found")

    # Prevent double-claiming.
    other = db.execute(
        select(BusinessProfile).where(
            BusinessProfile.claimed_place_id == payload.place_id,
            BusinessProfile.user_id != user.id,
        )
    ).scalar_one_or_none()
    if other is not None:
        raise HTTPException(
            status_code=409,
            detail="That place has already been claimed by another business.",
        )

    profile = db.get(BusinessProfile, user.id)
    if profile is None:
        raise HTTPException(status_code=404, detail="Business profile not found")
    profile.claimed_place_id = payload.place_id
    db.commit()
    db.refresh(profile)
    return profile


@router.post("/subscribe", response_model=CheckoutSessionOut)
def subscribe(
    payload: SubscribeRequest,
    db: Session = Depends(get_db),
    user: User = Depends(current_business_user),
) -> CheckoutSessionOut:
    profile = db.get(BusinessProfile, user.id)
    if profile is None:
        raise HTTPException(status_code=404, detail="Business profile not found")
    if profile.claimed_place_id is None:
        raise HTTPException(
            status_code=400,
            detail="Claim a place before subscribing — you can't feature a place you haven't claimed.",
        )

    if profile.stripe_customer_id is None:
        cust_id = stripe_service.create_or_get_customer(
            business_user_id=user.id,
            email=user.email,
            name=profile.business_name,
        )
        if cust_id:
            profile.stripe_customer_id = cust_id
            db.commit()

    url, is_mock = stripe_service.create_checkout_session(
        business_user_id=user.id,
        customer_id=profile.stripe_customer_id,
        customer_email=user.email,
        plan=payload.plan,
    )

    if is_mock:
        # In mock mode, immediately mark the subscription as active so the
        # rest of the flow demos end-to-end without a real Stripe account.
        _apply_subscription(db, profile, payload.plan)

    return CheckoutSessionOut(url=url, is_mock=is_mock)


@router.post("/portal", response_model=CheckoutSessionOut)
def billing_portal(
    db: Session = Depends(get_db),
    user: User = Depends(current_business_user),
) -> CheckoutSessionOut:
    profile = db.get(BusinessProfile, user.id)
    if profile is None or profile.stripe_customer_id is None:
        raise HTTPException(status_code=400, detail="No Stripe customer on file")
    url = stripe_service.create_portal_session(profile.stripe_customer_id)
    return CheckoutSessionOut(url=url, is_mock=not settings.stripe_enabled)


def _apply_subscription(db: Session, profile: BusinessProfile, plan: str) -> None:
    profile.plan = plan
    profile.subscription_status = "active"
    profile.current_period_end = datetime.now(timezone.utc) + timedelta(days=30)
    if profile.claimed_place_id:
        listing = db.get(FeaturedListing, profile.claimed_place_id)
        if listing is None:
            listing = FeaturedListing(
                place_id=profile.claimed_place_id,
                business_user_id=profile.user_id,
                plan=plan,
                featured_until=profile.current_period_end,
            )
            db.add(listing)
        else:
            listing.plan = plan
            listing.featured_until = profile.current_period_end
            listing.business_user_id = profile.user_id
    db.commit()
