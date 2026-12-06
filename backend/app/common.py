from uuid import UUID

from fastapi import HTTPException, status
from psycopg import Connection

from .auth import CurrentUser

POINT_SQL = "extensions.st_setsrid(extensions.st_makepoint(%s, %s), 4326)::extensions.geography"
LAT_LON_SQL = (
    "extensions.st_y({col}::extensions.geometry) as lat, extensions.st_x({col}::extensions.geometry) as lon"
)

PROFESSIONAL_ROLES = {"veterinarian", "officer", "admin"}


def not_found(what: str = "Record") -> HTTPException:
    return HTTPException(status.HTTP_404_NOT_FOUND, f"{what} not found")


def forbidden() -> HTTPException:
    return HTTPException(status.HTTP_403_FORBIDDEN, "You do not have access to this record")


def check_case_access(db: Connection, user: CurrentUser, case_id: UUID) -> dict:
    """Return the case row if the user may see it, otherwise raise 404/403."""
    row = db.execute(
        "select id, farmer_id, assigned_vet_id, animal_id, status from cases where id = %s", (case_id,)
    ).fetchone()
    if row is None:
        raise not_found("Case")
    if user.role in PROFESSIONAL_ROLES:
        return row
    if user.role == "farmer" and row["farmer_id"] == user.id:
        return row
    if user.role == "lab":
        has_request = db.execute(
            "select 1 from lab_requests where case_id = %s limit 1", (case_id,)
        ).fetchone()
        if has_request:
            return row
    raise forbidden()


def check_animal_access(db: Connection, user: CurrentUser, animal_id: UUID, write: bool = False) -> dict:
    row = db.execute("select id, owner_id from animals where id = %s", (animal_id,)).fetchone()
    if row is None:
        raise not_found("Animal")
    if row["owner_id"] == user.id:
        return row
    if user.role in PROFESSIONAL_ROLES and not (write and user.role == "officer"):
        return row
    raise forbidden()


# Rough bounding box of India. The service is for Indian farmers; points outside it come from emulators or
# phones with a wrong GPS fix and would put cases on the wrong map.
INDIA_LAT = (6.0, 37.6)
INDIA_LON = (68.0, 97.5)


def in_india(lat: float | None, lon: float | None) -> bool:
    return (
        lat is not None and lon is not None
        and INDIA_LAT[0] <= lat <= INDIA_LAT[1] and INDIA_LON[0] <= lon <= INDIA_LON[1]
    )
