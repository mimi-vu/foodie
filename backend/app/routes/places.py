"""Public places API — list, detail, search. No auth required."""
from __future__ import annotations

import math
from typing import List, Optional

from fastapi import APIRouter, Depends, HTTPException, Query
from sqlalchemy import and_, or_, select
from sqlalchemy.orm import Session, selectinload

from ..db import get_db
from ..models import Dish, FeaturedListing, Place, Reel
from ..schemas import DishOut, PlaceOut, ReelOut

router = APIRouter(prefix="/v1/places", tags=["places"])


def _serialize_reel(r: Reel) -> ReelOut:
    return ReelOut.model_validate(
        {
            "id": r.id,
            "source": r.source,
            "external_url": r.external_url,
            "thumbnail_url": r.thumbnail_url,
            "author_handle": r.author_handle,
            "author_display_name": r.author_display_name,
            "caption": r.caption,
            "view_count": r.view_count,
            "like_count": r.like_count,
            "posted_at": r.posted_at,
            "ai_summary": r.ai_summary,
            "mentioned_dish_ids": [d.id for d in r.mentioned_dishes],
        }
    )


def _serialize_place(p: Place) -> PlaceOut:
    featured = p.featured
    return PlaceOut.model_validate(
        {
            "id": p.id,
            "name": p.name,
            "address": p.address,
            "neighborhood": p.neighborhood,
            "latitude": p.latitude,
            "longitude": p.longitude,
            "cuisines": list(p.cuisines or []),
            "price_tier": p.price_tier,
            "hero_image_url": p.hero_image_url,
            "images": list(p.images or []),
            "rating": float(p.rating),
            "social_mentions": p.social_mentions,
            "trend_score": p.trend_score,
            "summary": p.summary,
            "recommended_by": list(p.recommended_by or []),
            "opening_hours_today": p.opening_hours_today,
            "reels": [_serialize_reel(r) for r in p.reels],
            "dishes": [DishOut.model_validate(d, from_attributes=True) for d in p.dishes],
            "isFeatured": featured is not None,
            "featuredPlan": featured.plan if featured else None,
        }
    )


def _haversine_km(lat1: float, lng1: float, lat2: float, lng2: float) -> float:
    R = 6371.0088
    dlat = math.radians(lat2 - lat1)
    dlng = math.radians(lng2 - lng1)
    a = (
        math.sin(dlat / 2) ** 2
        + math.cos(math.radians(lat1)) * math.cos(math.radians(lat2)) * math.sin(dlng / 2) ** 2
    )
    return 2 * R * math.asin(math.sqrt(a))


@router.get("", response_model=List[PlaceOut])
def list_places(
    db: Session = Depends(get_db),
    cuisines: Optional[str] = Query(default=None, description="CSV of cuisine slugs"),
    price: Optional[str] = Query(default=None, description="CSV of price tiers 1..4"),
    min_trend: int = Query(default=0, ge=0, le=100),
    sort: str = Query(default="trending"),
    q: Optional[str] = Query(default=None, description="Free-text search"),
    lat: Optional[float] = None,
    lng: Optional[float] = None,
    radius_km: Optional[float] = None,
    limit: int = Query(default=200, le=500),
    offset: int = Query(default=0, ge=0),
) -> List[PlaceOut]:
    stmt = (
        select(Place)
        .options(
            selectinload(Place.reels).selectinload(Reel.mentioned_dishes),
            selectinload(Place.dishes),
            selectinload(Place.featured),
        )
        .where(Place.trend_score >= min_trend)
    )

    if cuisines:
        wanted = [c.strip() for c in cuisines.split(",") if c.strip()]
        if wanted:
            stmt = stmt.where(Place.cuisines.overlap(wanted))

    if price:
        try:
            tiers = [int(p) for p in price.split(",") if p.strip()]
            stmt = stmt.where(Place.price_tier.in_(tiers))
        except ValueError:
            raise HTTPException(status_code=400, detail="Invalid price parameter")

    if q:
        like = f"%{q.lower()}%"
        stmt = stmt.where(
            or_(
                Place.name.ilike(like),
                Place.neighborhood.ilike(like),
                Place.summary.ilike(like),
            )
        )

    rows = list(db.execute(stmt).scalars().unique().all())

    if lat is not None and lng is not None and radius_km is not None:
        rows = [r for r in rows if _haversine_km(lat, lng, r.latitude, r.longitude) <= radius_km]

    if sort == "rating":
        rows.sort(key=lambda r: float(r.rating), reverse=True)
    elif sort == "mentions":
        rows.sort(key=lambda r: r.social_mentions, reverse=True)
    elif sort == "distance" and lat is not None and lng is not None:
        rows.sort(key=lambda r: _haversine_km(lat, lng, r.latitude, r.longitude))
    else:
        rows.sort(key=lambda r: r.trend_score, reverse=True)

    # Featured listings get a permanent bump to the front of carousels.
    rows.sort(key=lambda r: r.featured is not None, reverse=True)

    return [_serialize_place(p) for p in rows[offset : offset + limit]]


@router.get("/{place_id}", response_model=PlaceOut)
def get_place(place_id: str, db: Session = Depends(get_db)) -> PlaceOut:
    stmt = (
        select(Place)
        .options(
            selectinload(Place.reels).selectinload(Reel.mentioned_dishes),
            selectinload(Place.dishes),
            selectinload(Place.featured),
        )
        .where(Place.id == place_id)
    )
    place = db.execute(stmt).scalar_one_or_none()
    if place is None:
        raise HTTPException(status_code=404, detail="Place not found")
    return _serialize_place(place)
