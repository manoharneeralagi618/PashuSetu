from typing import Literal
from uuid import UUID

from fastapi import APIRouter, Depends, HTTPException, status
from psycopg import Connection
from pydantic import BaseModel, Field

from ..auth import CurrentUser, get_current_user, require_roles
from ..common import LAT_LON_SQL, POINT_SQL, not_found
from ..db import get_db

router = APIRouter(prefix="/alerts", tags=["alerts"])

ALERT_SQL = f"""
    select al.id, al.title, al.message, al.severity, al.disease_code, d.name_en as disease_name,
           d.name_kn as disease_name_kn, d.name_hi as disease_name_hi,
           al.radius_m, al.active, al.created_at, al.expires_at, p.full_name as created_by_name,
           {LAT_LON_SQL.format(col='al.center')}
    from alerts al
    join profiles p on p.id = al.created_by
    left join diseases d on d.code = al.disease_code
"""
ACTIVE = "al.active and (al.expires_at is null or al.expires_at > now())"


class AlertIn(BaseModel):
    title: str = Field(..., min_length=3, max_length=150)
    message: str = Field(..., min_length=3, max_length=2000)
    severity: Literal["info", "warning", "critical"] = "warning"
    disease_code: str | None = None
    lat: float = Field(..., ge=-90, le=90)
    lon: float = Field(..., ge=-180, le=180)
    radius_m: int = Field(10000, ge=100, le=200000)
    expires_in_days: int | None = Field(14, ge=1, le=180)


class AlertUpdate(BaseModel):
    active: bool


@router.post("", status_code=status.HTTP_201_CREATED)
def create_alert(body: AlertIn, user: CurrentUser = Depends(require_roles("officer")), db: Connection = Depends(get_db)):
    if body.disease_code and not db.execute("select 1 from diseases where code = %s", (body.disease_code,)).fetchone():
        raise HTTPException(status.HTTP_422_UNPROCESSABLE_CONTENT, "Unknown disease code")
    row = db.execute(
        f"""
        insert into alerts (created_by, disease_code, severity, title, message, center, radius_m, expires_at)
        values (%s, %s, %s, %s, %s, {POINT_SQL}, %s,
                case when %s::int is null then null else now() + make_interval(days => %s::int) end)
        returning id
        """,
        (user.id, body.disease_code, body.severity, body.title, body.message, body.lon, body.lat, body.radius_m,
         body.expires_in_days, body.expires_in_days),
    ).fetchone()
    return db.execute(ALERT_SQL + " where al.id = %s", (row["id"],)).fetchone()


@router.get("")
def list_alerts(user: CurrentUser = Depends(get_current_user), db: Connection = Depends(get_db)):
    """Officers and vets see all recent alerts. Farmers see active alerts covering their location."""
    if user.role in ("officer", "veterinarian", "admin"):
        return db.execute(ALERT_SQL + " order by al.created_at desc limit 100").fetchall()

    # Farmer location: saved profile point, otherwise the most recent case location.
    return db.execute(
        ALERT_SQL
        + f"""
        where {ACTIVE} and extensions.st_dwithin(
            al.center,
            coalesce(
                (select location from profiles where id = %s),
                (select location from cases where farmer_id = %s and location is not null
                 order by created_at desc limit 1)
            ),
            al.radius_m)
        order by al.created_at desc
        """,
        (user.id, user.id),
    ).fetchall()


@router.patch("/{alert_id}")
def update_alert(
    alert_id: UUID, body: AlertUpdate,
    user: CurrentUser = Depends(require_roles("officer")),
    db: Connection = Depends(get_db),
):
    row = db.execute("update alerts set active = %s where id = %s returning id", (body.active, alert_id)).fetchone()
    if row is None:
        raise not_found("Alert")
    return db.execute(ALERT_SQL + " where al.id = %s", (alert_id,)).fetchone()
