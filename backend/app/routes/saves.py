"""Save / unsave a place. Requires a logged-in user."""
from __future__ import annotations

from typing import List

from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy import delete, select
from sqlalchemy.exc import IntegrityError
from sqlalchemy.orm import Session, selectinload

from ..db import get_db
from ..deps import current_user
from ..models import Place, Reel, SavedPlace, User
from ..schemas import PlaceOut
from .places import _serialize_place

router = APIRouter(tags=["saves"])


@router.post("/v1/places/{place_id}/save", status_code=204)
def save_place(
    place_id: str,
    db: Session = Depends(get_db),
    user: User = Depends(current_user),
):
    place = db.get(Place, place_id)
    if place is None:
        raise HTTPException(status_code=404, detail="Place not found")
    db.add(SavedPlace(user_id=user.id, place_id=place_id))
    try:
        db.commit()
    except IntegrityError:
        db.rollback()  # Already saved — idempotent.


@router.delete("/v1/places/{place_id}/save", status_code=204)
def unsave_place(
    place_id: str,
    db: Session = Depends(get_db),
    user: User = Depends(current_user),
):
    db.execute(
        delete(SavedPlace).where(
            SavedPlace.user_id == user.id,
            SavedPlace.place_id == place_id,
        )
    )
    db.commit()


@router.get("/v1/me/saves", response_model=List[PlaceOut])
def list_saved(
    db: Session = Depends(get_db),
    user: User = Depends(current_user),
) -> List[PlaceOut]:
    stmt = (
        select(SavedPlace)
        .where(SavedPlace.user_id == user.id)
        .options(
            selectinload(SavedPlace.place)
            .selectinload(Place.reels)
            .selectinload(Reel.mentioned_dishes),
            selectinload(SavedPlace.place).selectinload(Place.dishes),
            selectinload(SavedPlace.place).selectinload(Place.featured),
        )
        .order_by(SavedPlace.saved_at.desc())
    )
    rows = db.execute(stmt).scalars().all()
    return [_serialize_place(s.place) for s in rows if s.place is not None]


@router.get("/v1/me/saves/ids", response_model=List[str])
def list_saved_ids(
    db: Session = Depends(get_db),
    user: User = Depends(current_user),
) -> List[str]:
    rows = db.execute(
        select(SavedPlace.place_id).where(SavedPlace.user_id == user.id)
    ).all()
    return [r[0] for r in rows]
