"""Business-account schemas."""
from __future__ import annotations

from datetime import datetime
from typing import Literal, Optional

from pydantic import BaseModel, ConfigDict, EmailStr, Field

BusinessPlan = Literal["listed", "featured", "spotlight"]
SubscriptionStatus = Literal[
    "none", "trialing", "active", "past_due", "canceled", "incomplete"
]


class BusinessProfileOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    user_id: str
    business_name: str
    contact_phone: Optional[str]
    contact_email: Optional[EmailStr]
    website: Optional[str]
    claimed_place_id: Optional[str]
    plan: BusinessPlan
    subscription_status: SubscriptionStatus
    current_period_end: Optional[datetime]
    created_at: datetime


class BusinessUpdate(BaseModel):
    business_name: Optional[str] = Field(default=None, min_length=1, max_length=200)
    contact_phone: Optional[str] = Field(default=None, max_length=40)
    contact_email: Optional[EmailStr] = None
    website: Optional[str] = Field(default=None, max_length=500)


class ClaimRequest(BaseModel):
    place_id: str = Field(min_length=1, max_length=64)


class SubscribeRequest(BaseModel):
    plan: Literal["featured", "spotlight"]


class CheckoutSessionOut(BaseModel):
    url: str
    is_mock: bool = False
