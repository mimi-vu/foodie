"""Places, the reels that surfaced them, dishes featured in those reels, and any
business-paid 'featured listing' boost."""
from __future__ import annotations

import enum
import uuid
from datetime import datetime
from typing import TYPE_CHECKING, List, Optional

from sqlalchemy import (
    DateTime,
    Enum,
    Float,
    ForeignKey,
    Integer,
    Numeric,
    String,
    Table,
    Column,
    func,
)
from sqlalchemy.dialects.postgresql import ARRAY, UUID
from sqlalchemy.orm import Mapped, mapped_column, relationship

from ..db import Base

if TYPE_CHECKING:
    from .business import BusinessProfile
    from .saves import SavedPlace


class Cuisine(str, enum.Enum):
    italian = "italian"
    japanese = "japanese"
    korean = "korean"
    vietnamese = "vietnamese"
    thai = "thai"
    chinese = "chinese"
    mexican = "mexican"
    american = "american"
    french = "french"
    spanish = "spanish"
    middle_eastern = "middle_eastern"
    indian = "indian"
    mediterranean = "mediterranean"
    brunch = "brunch"
    cafe = "cafe"
    dessert = "dessert"
    bakery = "bakery"
    vegan = "vegan"
    seafood = "seafood"
    bbq = "bbq"
    fusion = "fusion"


# Junction table: which dishes are mentioned in which reels.
ReelDishMention = Table(
    "reel_dish_mentions",
    Base.metadata,
    Column("reel_id", String(64), ForeignKey("reels.id", ondelete="CASCADE"), primary_key=True),
    Column("dish_id", String(64), ForeignKey("dishes.id", ondelete="CASCADE"), primary_key=True),
)


class Place(Base):
    __tablename__ = "places"

    id: Mapped[str] = mapped_column(String(64), primary_key=True)
    name: Mapped[str] = mapped_column(String(200), nullable=False)
    address: Mapped[str] = mapped_column(String(500), nullable=False)
    neighborhood: Mapped[str] = mapped_column(String(200), nullable=False)
    latitude: Mapped[float] = mapped_column(Float, nullable=False)
    longitude: Mapped[float] = mapped_column(Float, nullable=False)
    cuisines: Mapped[List[str]] = mapped_column(ARRAY(String), nullable=False, default=list)
    price_tier: Mapped[int] = mapped_column(Integer, nullable=False)
    hero_image_url: Mapped[str] = mapped_column(String(1000), nullable=False)
    images: Mapped[List[str]] = mapped_column(ARRAY(String), nullable=False, default=list)
    rating: Mapped[float] = mapped_column(Numeric(3, 2), nullable=False, default=0)
    social_mentions: Mapped[int] = mapped_column(Integer, nullable=False, default=0)
    trend_score: Mapped[int] = mapped_column(Integer, nullable=False, default=0, index=True)
    summary: Mapped[str] = mapped_column(String(2000), nullable=False, default="")
    recommended_by: Mapped[List[str]] = mapped_column(ARRAY(String), nullable=False, default=list)
    opening_hours_today: Mapped[str] = mapped_column(String(200), nullable=False, default="")

    created_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), server_default=func.now(), nullable=False
    )

    reels: Mapped[List["Reel"]] = relationship(
        back_populates="place", cascade="all, delete-orphan", order_by="Reel.view_count.desc()"
    )
    dishes: Mapped[List["Dish"]] = relationship(
        back_populates="place", cascade="all, delete-orphan"
    )
    featured: Mapped[Optional["FeaturedListing"]] = relationship(
        back_populates="place", uselist=False, cascade="all, delete-orphan"
    )
    claimed_by: Mapped[Optional["BusinessProfile"]] = relationship(back_populates="claimed_place")
    saves: Mapped[List["SavedPlace"]] = relationship(
        back_populates="place", cascade="all, delete-orphan"
    )


class Reel(Base):
    __tablename__ = "reels"

    id: Mapped[str] = mapped_column(String(64), primary_key=True)
    place_id: Mapped[str] = mapped_column(
        String(64), ForeignKey("places.id", ondelete="CASCADE"), index=True, nullable=False
    )
    source: Mapped[str] = mapped_column(String(16), nullable=False)
    external_url: Mapped[str] = mapped_column(String(1000), nullable=False)
    thumbnail_url: Mapped[str] = mapped_column(String(1000), nullable=False)
    author_handle: Mapped[str] = mapped_column(String(120), nullable=False)
    author_display_name: Mapped[str] = mapped_column(String(120), nullable=False)
    caption: Mapped[str] = mapped_column(String(2000), nullable=False, default="")
    view_count: Mapped[int] = mapped_column(Integer, nullable=False, default=0)
    like_count: Mapped[int] = mapped_column(Integer, nullable=False, default=0)
    posted_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), nullable=False)
    ai_summary: Mapped[str] = mapped_column(String(2000), nullable=False, default="")

    place: Mapped["Place"] = relationship(back_populates="reels")
    mentioned_dishes: Mapped[List["Dish"]] = relationship(
        secondary=ReelDishMention,
        back_populates="mentioned_in",
    )


class Dish(Base):
    __tablename__ = "dishes"

    id: Mapped[str] = mapped_column(String(64), primary_key=True)
    place_id: Mapped[str] = mapped_column(
        String(64), ForeignKey("places.id", ondelete="CASCADE"), index=True, nullable=False
    )
    name: Mapped[str] = mapped_column(String(200), nullable=False)
    description: Mapped[str] = mapped_column(String(1000), nullable=False, default="")
    price_cents: Mapped[Optional[int]] = mapped_column(Integer)
    currency: Mapped[str] = mapped_column(String(3), nullable=False, default="AUD")
    image_url: Mapped[Optional[str]] = mapped_column(String(1000))
    praise_quote: Mapped[Optional[str]] = mapped_column(String(500))
    recommendation_strength: Mapped[int] = mapped_column(Integer, nullable=False, default=3)

    place: Mapped["Place"] = relationship(back_populates="dishes")
    mentioned_in: Mapped[List["Reel"]] = relationship(
        secondary=ReelDishMention,
        back_populates="mentioned_dishes",
    )


class FeaturedListing(Base):
    """When a business pays for 'Featured' or 'Spotlight', a row is inserted here.
    The frontend uses this to boost the place in carousels and add a badge.
    """

    __tablename__ = "featured_listings"

    place_id: Mapped[str] = mapped_column(
        String(64), ForeignKey("places.id", ondelete="CASCADE"), primary_key=True
    )
    business_user_id: Mapped[str] = mapped_column(
        UUID(as_uuid=False), ForeignKey("users.id", ondelete="CASCADE"), nullable=False
    )
    plan: Mapped[str] = mapped_column(String(32), nullable=False)
    featured_until: Mapped[datetime] = mapped_column(DateTime(timezone=True), nullable=False)
    created_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), server_default=func.now(), nullable=False
    )

    place: Mapped["Place"] = relationship(back_populates="featured")
