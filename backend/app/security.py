"""Password hashing (Argon2id) + JWT issuance/validation."""
from __future__ import annotations

import secrets
import uuid
from datetime import datetime, timedelta, timezone
from typing import Literal, TypedDict

import jwt
from argon2 import PasswordHasher
from argon2.exceptions import InvalidHashError, VerifyMismatchError

from .config import get_settings

settings = get_settings()
_hasher = PasswordHasher()


def hash_password(plaintext: str) -> str:
    """Hash a plaintext password with Argon2id (memory-hard, modern)."""
    return _hasher.hash(plaintext)


def verify_password(plaintext: str, password_hash: str) -> bool:
    """Constant-time verification. Returns False on any failure."""
    try:
        return _hasher.verify(password_hash, plaintext)
    except (VerifyMismatchError, InvalidHashError, ValueError):
        return False


TokenType = Literal["access", "refresh"]


class TokenPayload(TypedDict):
    sub: str
    typ: TokenType
    iat: int
    exp: int
    jti: str


def _build_token(subject: str, typ: TokenType, ttl: timedelta) -> str:
    now = datetime.now(tz=timezone.utc)
    payload: TokenPayload = {
        "sub": subject,
        "typ": typ,
        "iat": int(now.timestamp()),
        "exp": int((now + ttl).timestamp()),
        "jti": uuid.uuid4().hex,
    }
    return jwt.encode(payload, settings.jwt_secret_key, algorithm=settings.jwt_algorithm)


def create_access_token(subject: str) -> str:
    return _build_token(
        subject,
        "access",
        timedelta(minutes=settings.access_token_ttl_minutes),
    )


def create_refresh_token(subject: str) -> str:
    return _build_token(
        subject,
        "refresh",
        timedelta(days=settings.refresh_token_ttl_days),
    )


def decode_token(token: str, expected_type: TokenType) -> TokenPayload:
    """Decode + validate. Raises `jwt.InvalidTokenError` subclasses on failure."""
    payload = jwt.decode(token, settings.jwt_secret_key, algorithms=[settings.jwt_algorithm])
    if payload.get("typ") != expected_type:
        raise jwt.InvalidTokenError(f"Expected {expected_type} token, got {payload.get('typ')}")
    return payload  # type: ignore[return-value]


def generate_random_token(num_bytes: int = 32) -> str:
    """For one-off opaque tokens (verification, reset). Not used in v1."""
    return secrets.token_urlsafe(num_bytes)
