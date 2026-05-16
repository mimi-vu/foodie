"""Seed the database with the same `mock_places.json` the iOS app uses.

Idempotent: safe to re-run. If a place already exists by id, we skip it.

Usage (inside docker compose):
    python seed.py

Usage locally with the iOS app's JSON file as source of truth:
    python seed.py ../Foodie/Resources/mock_places.json
"""
from __future__ import annotations

import json
import logging
import sys
from datetime import datetime
from pathlib import Path

from sqlalchemy import select
from sqlalchemy.orm import Session

from app.db import SessionLocal
from app.models import Dish, Place, Reel

log = logging.getLogger("seed")
logging.basicConfig(level=logging.INFO, format="%(levelname)s %(name)s: %(message)s")


def _parse_iso(s: str) -> datetime:
    if s.endswith("Z"):
        s = s.replace("Z", "+00:00")
    return datetime.fromisoformat(s)


def seed_from_file(path: Path, db: Session) -> int:
    data = json.loads(path.read_text())
    inserted = 0
    for p in data:
        if db.get(Place, p["id"]) is not None:
            log.info("place %s already present — skipping", p["id"])
            continue

        place = Place(
            id=p["id"],
            name=p["name"],
            address=p["address"],
            neighborhood=p["neighborhood"],
            latitude=p["latitude"],
            longitude=p["longitude"],
            cuisines=p["cuisines"],
            price_tier=p["priceTier"],
            hero_image_url=p["heroImageURL"],
            images=p.get("images", []),
            rating=p["rating"],
            social_mentions=p["socialMentions"],
            trend_score=p["trendScore"],
            summary=p["summary"],
            recommended_by=p["recommendedBy"],
            opening_hours_today=p["openingHoursToday"],
        )
        db.add(place)
        db.flush()

        dish_objs: dict[str, Dish] = {}
        for d in p.get("dishes", []):
            dish = Dish(
                id=d["id"],
                place_id=place.id,
                name=d["name"],
                description=d.get("description", ""),
                price_cents=d.get("priceCents"),
                currency=d.get("currency", "AUD"),
                image_url=d.get("imageURL"),
                praise_quote=d.get("praiseQuote"),
                recommendation_strength=d.get("recommendationStrength", 3),
            )
            db.add(dish)
            dish_objs[d["id"]] = dish
        db.flush()

        for r in p.get("reels", []):
            reel = Reel(
                id=r["id"],
                place_id=place.id,
                source=r["source"],
                external_url=r["externalURL"],
                thumbnail_url=r["thumbnailURL"],
                author_handle=r["authorHandle"],
                author_display_name=r["authorDisplayName"],
                caption=r.get("caption", ""),
                view_count=r["viewCount"],
                like_count=r["likeCount"],
                posted_at=_parse_iso(r["postedAt"]),
                ai_summary=r.get("aiSummary", ""),
            )
            for did in r.get("mentionedDishIDs", []):
                if did in dish_objs:
                    reel.mentioned_dishes.append(dish_objs[did])
            db.add(reel)

        inserted += 1

    db.commit()
    return inserted


def main() -> None:
    if len(sys.argv) > 1:
        candidates = [Path(sys.argv[1])]
    else:
        candidates = [
            Path(__file__).parent / "seed_data" / "mock_places.json",
            Path(__file__).parent.parent / "Foodie" / "Resources" / "mock_places.json",
            Path("/code/seed_data/mock_places.json"),
        ]

    src = next((p for p in candidates if p.exists()), None)
    if src is None:
        log.error("No mock_places.json found. Tried: %s", candidates)
        sys.exit(1)

    log.info("seeding from %s", src)
    db = SessionLocal()
    try:
        n = seed_from_file(src, db)
        log.info("seeded %d places", n)
    finally:
        db.close()


if __name__ == "__main__":
    main()
