from typing import Literal

from fastapi import APIRouter, Depends, HTTPException, status
from psycopg import Connection
from pydantic import BaseModel, Field

from ..auth import CurrentUser, get_current_user
from ..common import LAT_LON_SQL, POINT_SQL, in_india
from ..db import get_db

router = APIRouter(prefix="/me", tags=["profile"])


class ProfileUpdate(BaseModel):
    full_name: str | None = Field(None, max_length=120)
    phone: str | None = Field(None, max_length=20)
    language: Literal["en", "kn", "hi"] | None = None
    village: str | None = Field(None, max_length=120)
    district: str | None = Field(None, max_length=120)
    state: str | None = Field(None, max_length=120)
    lat: float | None = Field(None, ge=-90, le=90)
    lon: float | None = Field(None, ge=-180, le=180)


def _load(db: Connection, user_id) -> dict:
    return db.execute(
        f"""
        select p.id, u.email, p.role, p.full_name, p.phone, p.language, p.village, p.district, p.state,
               {LAT_LON_SQL.format(col='p.location')}
        from profiles p join auth.users u on u.id = p.id
        where p.id = %s
        """,
        (user_id,),
    ).fetchone()


@router.get("")
def get_me(user: CurrentUser = Depends(get_current_user), db: Connection = Depends(get_db)):
    return _load(db, user.id)


@router.patch("")
def update_me(body: ProfileUpdate, user: CurrentUser = Depends(get_current_user), db: Connection = Depends(get_db)):
    fields = body.model_dump(exclude_unset=True, exclude={"lat", "lon"})
    sets, params = [], []
    for k, v in fields.items():
        sets.append(f"{k} = %s")
        params.append(v)
    if body.lat is not None and body.lon is not None:
        if not in_india(body.lat, body.lon):
            raise HTTPException(status.HTTP_422_UNPROCESSABLE_CONTENT, "Location must be inside India")
        sets.append(f"location = {POINT_SQL}")
        params += [body.lon, body.lat]
    if sets:
        db.execute(f"update profiles set {', '.join(sets)} where id = %s", (*params, user.id))
    return _load(db, user.id)
