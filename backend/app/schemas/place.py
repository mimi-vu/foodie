"""Place / Reel / Dish schemas — identical JSON shape to the iOS app's models so the
existing `Foodie/Resources/mock_places.json` decodes against this API directly."""
from __future__ import annotations

from datetime import datetime
from typing import List, Literal, Optional

from pydantic import BaseModel, ConfigDict, Field

ReelSource = Literal["tiktok", "reels"]
SortOrder = Literal["trending", "rating", "distance", "mentions"]


class DishOut(BaseModel):
    model_config = ConfigDict(from_attributes=True, populate_by_name=True)

    id: str
    name: str
    description: str
    priceCents: Optional[int] = Field(default=None, alias="price_cents")
    currency: str
    imageURL: Optional[str] = Field(default=None, alias="image_url")
    praiseQuote: Optional[str] = Field(default=None, alias="praise_quote")
    recommendationStrength: int = Field(alias="recommendation_strength")


class ReelOut(BaseModel):
    model_config = ConfigDict(from_attributes=True, populate_by_name=True)

    id: str
    source: ReelSource
    externalURL: str = Field(alias="external_url")
    thumbnailURL: str = Field(alias="thumbnail_url")
    authorHandle: str = Field(alias="author_handle")
    authorDisplayName: str = Field(alias="author_display_name")
    caption: str
    viewCount: int = Field(alias="view_count")
    likeCount: int = Field(alias="like_count")
    postedAt: datetime = Field(alias="posted_at")
    aiSummary: str = Field(alias="ai_summary")
    mentionedDishIDs: List[str] = Field(default_factory=list, alias="mentioned_dish_ids")


class PlaceOut(BaseModel):
    """Full place payload, matches the iOS `Place` struct field-for-field."""

    model_config = ConfigDict(from_attributes=True, populate_by_name=True)

    id: str
    name: str
    address: str
    neighborhood: str
    latitude: float
    longitude: float
    cuisines: List[str]
    priceTier: int = Field(alias="price_tier")
    heroImageURL: str = Field(alias="hero_image_url")
    images: List[str]
    rating: float
    socialMentions: int = Field(alias="social_mentions")
    trendScore: int = Field(alias="trend_score")
    summary: str
    recommendedBy: List[str] = Field(alias="recommended_by")
    openingHoursToday: str = Field(alias="opening_hours_today")
    reels: List[ReelOut]
    dishes: List[DishOut]
    isFeatured: bool = Field(default=False)
    featuredPlan: Optional[str] = Field(default=None)


class PlaceListItem(PlaceOut):
    """Same shape as PlaceOut for v1 — the list endpoint returns full objects."""


class PlaceQuery(BaseModel):
    cuisines: Optional[List[str]] = None
    price: Optional[List[int]] = None
    min_trend: int = 0
    sort: SortOrder = "trending"
    q: Optional[str] = None
    lat: Optional[float] = None
    lng: Optional[float] = None
    radius_km: Optional[float] = None
    limit: int = 100
    offset: int = 0


class SavedPlaceOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    place_id: str
    saved_at: datetime
    place: PlaceOut
