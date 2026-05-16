"""Settings loaded from environment via pydantic-settings."""
from __future__ import annotations

from functools import lru_cache
from typing import List

from pydantic import Field
from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    model_config = SettingsConfigDict(env_file=".env", env_file_encoding="utf-8", extra="ignore")

    database_url: str = Field(
        default="postgresql+psycopg://foodie:foodie_dev_password@db:5432/foodie",
        alias="DATABASE_URL",
    )

    jwt_secret_key: str = Field(default="dev-only-secret", alias="JWT_SECRET_KEY")
    jwt_algorithm: str = "HS256"
    access_token_ttl_minutes: int = 30
    refresh_token_ttl_days: int = 30

    cors_origins_csv: str = Field(default="http://localhost:3000", alias="CORS_ORIGINS")

    stripe_api_key: str = Field(default="", alias="STRIPE_API_KEY")
    stripe_webhook_secret: str = Field(default="", alias="STRIPE_WEBHOOK_SECRET")
    stripe_price_featured: str = Field(default="", alias="STRIPE_PRICE_FEATURED")
    stripe_price_spotlight: str = Field(default="", alias="STRIPE_PRICE_SPOTLIGHT")

    success_url: str = Field(
        default="http://localhost:3000/business/dashboard?upgrade=success",
        alias="SUCCESS_URL",
    )
    cancel_url: str = Field(
        default="http://localhost:3000/business/dashboard?upgrade=cancel",
        alias="CANCEL_URL",
    )

    @property
    def cors_origins(self) -> List[str]:
        return [o.strip() for o in self.cors_origins_csv.split(",") if o.strip()]

    @property
    def stripe_enabled(self) -> bool:
        return bool(self.stripe_api_key)


@lru_cache(maxsize=1)
def get_settings() -> Settings:
    return Settings()  # type: ignore[call-arg]
