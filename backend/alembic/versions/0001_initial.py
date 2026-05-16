"""initial schema

Revision ID: 0001_initial
Revises:
Create Date: 2026-05-16

"""
from typing import Sequence, Union

import sqlalchemy as sa
from alembic import op
from sqlalchemy.dialects import postgresql

revision: str = "0001_initial"
down_revision: Union[str, None] = None
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None


def upgrade() -> None:
    op.create_table(
        "users",
        sa.Column("id", postgresql.UUID(as_uuid=False), primary_key=True),
        sa.Column("email", sa.String(320), nullable=False, unique=True, index=True),
        sa.Column("password_hash", sa.String(255), nullable=False),
        sa.Column("display_name", sa.String(120), nullable=False),
        sa.Column("account_type", sa.String(16), nullable=False, server_default="user"),
        sa.Column("is_active", sa.Boolean, nullable=False, server_default=sa.text("true")),
        sa.Column(
            "created_at",
            sa.DateTime(timezone=True),
            nullable=False,
            server_default=sa.func.now(),
        ),
    )
    op.create_index("ix_users_email", "users", ["email"], unique=True)

    op.create_table(
        "places",
        sa.Column("id", sa.String(64), primary_key=True),
        sa.Column("name", sa.String(200), nullable=False),
        sa.Column("address", sa.String(500), nullable=False),
        sa.Column("neighborhood", sa.String(200), nullable=False),
        sa.Column("latitude", sa.Float, nullable=False),
        sa.Column("longitude", sa.Float, nullable=False),
        sa.Column(
            "cuisines",
            postgresql.ARRAY(sa.String),
            nullable=False,
            server_default=sa.text("'{}'::text[]"),
        ),
        sa.Column("price_tier", sa.Integer, nullable=False),
        sa.Column("hero_image_url", sa.String(1000), nullable=False),
        sa.Column(
            "images",
            postgresql.ARRAY(sa.String),
            nullable=False,
            server_default=sa.text("'{}'::text[]"),
        ),
        sa.Column("rating", sa.Numeric(3, 2), nullable=False, server_default=sa.text("0")),
        sa.Column("social_mentions", sa.Integer, nullable=False, server_default=sa.text("0")),
        sa.Column("trend_score", sa.Integer, nullable=False, server_default=sa.text("0")),
        sa.Column("summary", sa.String(2000), nullable=False, server_default=""),
        sa.Column(
            "recommended_by",
            postgresql.ARRAY(sa.String),
            nullable=False,
            server_default=sa.text("'{}'::text[]"),
        ),
        sa.Column("opening_hours_today", sa.String(200), nullable=False, server_default=""),
        sa.Column(
            "created_at",
            sa.DateTime(timezone=True),
            nullable=False,
            server_default=sa.func.now(),
        ),
    )
    op.create_index("ix_places_trend_score", "places", ["trend_score"])

    op.create_table(
        "reels",
        sa.Column("id", sa.String(64), primary_key=True),
        sa.Column(
            "place_id",
            sa.String(64),
            sa.ForeignKey("places.id", ondelete="CASCADE"),
            nullable=False,
            index=True,
        ),
        sa.Column("source", sa.String(16), nullable=False),
        sa.Column("external_url", sa.String(1000), nullable=False),
        sa.Column("thumbnail_url", sa.String(1000), nullable=False),
        sa.Column("author_handle", sa.String(120), nullable=False),
        sa.Column("author_display_name", sa.String(120), nullable=False),
        sa.Column("caption", sa.String(2000), nullable=False, server_default=""),
        sa.Column("view_count", sa.Integer, nullable=False, server_default=sa.text("0")),
        sa.Column("like_count", sa.Integer, nullable=False, server_default=sa.text("0")),
        sa.Column("posted_at", sa.DateTime(timezone=True), nullable=False),
        sa.Column("ai_summary", sa.String(2000), nullable=False, server_default=""),
    )

    op.create_table(
        "dishes",
        sa.Column("id", sa.String(64), primary_key=True),
        sa.Column(
            "place_id",
            sa.String(64),
            sa.ForeignKey("places.id", ondelete="CASCADE"),
            nullable=False,
            index=True,
        ),
        sa.Column("name", sa.String(200), nullable=False),
        sa.Column("description", sa.String(1000), nullable=False, server_default=""),
        sa.Column("price_cents", sa.Integer, nullable=True),
        sa.Column("currency", sa.String(3), nullable=False, server_default="AUD"),
        sa.Column("image_url", sa.String(1000), nullable=True),
        sa.Column("praise_quote", sa.String(500), nullable=True),
        sa.Column(
            "recommendation_strength", sa.Integer, nullable=False, server_default=sa.text("3")
        ),
    )

    op.create_table(
        "reel_dish_mentions",
        sa.Column(
            "reel_id",
            sa.String(64),
            sa.ForeignKey("reels.id", ondelete="CASCADE"),
            primary_key=True,
        ),
        sa.Column(
            "dish_id",
            sa.String(64),
            sa.ForeignKey("dishes.id", ondelete="CASCADE"),
            primary_key=True,
        ),
    )

    op.create_table(
        "business_profiles",
        sa.Column(
            "user_id",
            postgresql.UUID(as_uuid=False),
            sa.ForeignKey("users.id", ondelete="CASCADE"),
            primary_key=True,
        ),
        sa.Column("business_name", sa.String(200), nullable=False),
        sa.Column("contact_phone", sa.String(40), nullable=True),
        sa.Column("contact_email", sa.String(320), nullable=True),
        sa.Column("website", sa.String(500), nullable=True),
        sa.Column(
            "claimed_place_id",
            sa.String(64),
            sa.ForeignKey("places.id", ondelete="SET NULL"),
            nullable=True,
            index=True,
        ),
        sa.Column("plan", sa.String(32), nullable=False, server_default="listed"),
        sa.Column("subscription_status", sa.String(32), nullable=False, server_default="none"),
        sa.Column("stripe_customer_id", sa.String(64), nullable=True, index=True),
        sa.Column("stripe_subscription_id", sa.String(64), nullable=True, index=True),
        sa.Column("current_period_end", sa.DateTime(timezone=True), nullable=True),
        sa.Column(
            "created_at",
            sa.DateTime(timezone=True),
            nullable=False,
            server_default=sa.func.now(),
        ),
    )

    op.create_table(
        "featured_listings",
        sa.Column(
            "place_id",
            sa.String(64),
            sa.ForeignKey("places.id", ondelete="CASCADE"),
            primary_key=True,
        ),
        sa.Column(
            "business_user_id",
            postgresql.UUID(as_uuid=False),
            sa.ForeignKey("users.id", ondelete="CASCADE"),
            nullable=False,
        ),
        sa.Column("plan", sa.String(32), nullable=False),
        sa.Column("featured_until", sa.DateTime(timezone=True), nullable=False),
        sa.Column(
            "created_at",
            sa.DateTime(timezone=True),
            nullable=False,
            server_default=sa.func.now(),
        ),
    )

    op.create_table(
        "saved_places",
        sa.Column(
            "user_id",
            postgresql.UUID(as_uuid=False),
            sa.ForeignKey("users.id", ondelete="CASCADE"),
            primary_key=True,
        ),
        sa.Column(
            "place_id",
            sa.String(64),
            sa.ForeignKey("places.id", ondelete="CASCADE"),
            primary_key=True,
        ),
        sa.Column(
            "saved_at",
            sa.DateTime(timezone=True),
            nullable=False,
            server_default=sa.func.now(),
        ),
    )


def downgrade() -> None:
    op.drop_table("saved_places")
    op.drop_table("featured_listings")
    op.drop_table("business_profiles")
    op.drop_table("reel_dish_mentions")
    op.drop_table("dishes")
    op.drop_table("reels")
    op.drop_index("ix_places_trend_score", table_name="places")
    op.drop_table("places")
    op.drop_index("ix_users_email", table_name="users")
    op.drop_table("users")
