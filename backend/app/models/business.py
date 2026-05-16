"""Business profile + subscription plan attached to a User with account_type='business'."""
from __future__ import annotations

from datetime import datetime
from typing import TYPE_CHECKING, Literal, Optional

from sqlalchemy import DateTime, ForeignKey, String, func
from sqlalchemy.dialects.postgresql import UUID
from sqlalchemy.orm import Mapped, mapped_column, relationship

from ..db import Base

if TYPE_CHECKING:
    from .place import Place
    from .user import User


SubscriptionStatus = Literal[
    "none",
    "trialing",
    "active",
    "past_due",
    "canceled",
    "incomplete",
]


class BusinessProfile(Base):
    __tablename__ = "business_profiles"

    user_id: Mapped[str] = mapped_column(
        UUID(as_uuid=False),
        ForeignKey("users.id", ondelete="CASCADE"),
        primary_key=True,
    )
    business_name: Mapped[str] = mapped_column(String(200), nullable=False)
    contact_phone: Mapped[Optional[str]] = mapped_column(String(40))
    contact_email: Mapped[Optional[str]] = mapped_column(String(320))
    website: Mapped[Optional[str]] = mapped_column(String(500))

    claimed_place_id: Mapped[Optional[str]] = mapped_column(
        String(64),
        ForeignKey("places.id", ondelete="SET NULL"),
        index=True,
    )

    plan: Mapped[str] = mapped_column(String(32), default="listed", nullable=False)
    subscription_status: Mapped[str] = mapped_column(String(32), default="none", nullable=False)
    stripe_customer_id: Mapped[Optional[str]] = mapped_column(String(64), index=True)
    stripe_subscription_id: Mapped[Optional[str]] = mapped_column(String(64), index=True)
    current_period_end: Mapped[Optional[datetime]] = mapped_column(DateTime(timezone=True))

    created_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), server_default=func.now(), nullable=False
    )

    user: Mapped["User"] = relationship(back_populates="business_profile")
    claimed_place: Mapped[Optional["Place"]] = relationship(back_populates="claimed_by")
