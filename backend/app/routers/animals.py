from datetime import date
from typing import Literal
from uuid import UUID

from fastapi import APIRouter, Depends, File, HTTPException, Response, UploadFile, status
from psycopg import Connection, errors
from pydantic import BaseModel, Field

from .. import storage
from ..auth import CurrentUser, get_current_user, require_roles
from ..common import check_animal_access
from ..db import get_db

router = APIRouter(prefix="/animals", tags=["animals"])

Species = Literal["cattle", "buffalo", "goat", "sheep", "other"]
Sex = Literal["female", "male"]


class AnimalIn(BaseModel):
    tag_number: str | None = Field(None, max_length=40)
    name: str | None = Field(None, max_length=80)
    species: Species = "cattle"
    breed: str | None = Field(None, max_length=80)
    sex: Sex | None = None
    birth_date: date | None = None
    notes: str | None = Field(None, max_length=1000)


class AnimalUpdate(BaseModel):
    tag_number: str | None = Field(None, max_length=40)
    name: str | None = Field(None, max_length=80)
    species: Species | None = None
    breed: str | None = Field(None, max_length=80)
    sex: Sex | None = None
    birth_date: date | None = None
    notes: str | None = Field(None, max_length=1000)


class VaccinationIn(BaseModel):
    vaccine: str = Field(..., min_length=1, max_length=120)
    given_on: date
    next_due: date | None = None
    given_by: str | None = Field(None, max_length=120)
    notes: str | None = Field(None, max_length=500)


ANIMAL_COLUMNS = """
    a.id, a.owner_id, a.tag_number, a.name, a.species, a.breed, a.sex, a.birth_date, a.photo_path, a.notes,
    a.created_at, a.updated_at,
    (select c.risk_level from cases c where c.animal_id = a.id order by c.created_at desc limit 1) as last_risk_level,
    (select c.status from cases c where c.animal_id = a.id order by c.created_at desc limit 1) as last_case_status,
    (select c.created_at from cases c where c.animal_id = a.id order by c.created_at desc limit 1) as last_checked_at
"""


def _with_photo_urls(rows: list[dict]) -> list[dict]:
    urls = storage.signed_urls("animal-photos", [r["photo_path"] for r in rows if r.get("photo_path")])
    for r in rows:
        r["photo_url"] = urls.get(r.pop("photo_path") or "")
    return rows


def _get(db: Connection, animal_id: UUID) -> dict:
    row = db.execute(f"select {ANIMAL_COLUMNS} from animals a where a.id = %s", (animal_id,)).fetchone()
    return _with_photo_urls([row])[0]


@router.get("")
def list_animals(user: CurrentUser = Depends(get_current_user), db: Connection = Depends(get_db)):
    rows = db.execute(
        f"select {ANIMAL_COLUMNS} from animals a where a.owner_id = %s order by a.created_at", (user.id,)
    ).fetchall()
    return _with_photo_urls(rows)


@router.post("", status_code=status.HTTP_201_CREATED)
def create_animal(body: AnimalIn, user: CurrentUser = Depends(require_roles("farmer")), db: Connection = Depends(get_db)):
    try:
        row = db.execute(
            """
            insert into animals (owner_id, tag_number, name, species, breed, sex, birth_date, notes)
            values (%s, %s, %s, %s, %s, %s, %s, %s) returning id
            """,
            (user.id, body.tag_number, body.name, body.species, body.breed, body.sex, body.birth_date, body.notes),
        ).fetchone()
    except errors.UniqueViolation:
        raise HTTPException(status.HTTP_409_CONFLICT, "An animal with this tag number already exists")
    return _get(db, row["id"])


@router.get("/{animal_id}")
def get_animal(animal_id: UUID, user: CurrentUser = Depends(get_current_user), db: Connection = Depends(get_db)):
    check_animal_access(db, user, animal_id)
    return _get(db, animal_id)


@router.patch("/{animal_id}")
def update_animal(
    animal_id: UUID, body: AnimalUpdate, user: CurrentUser = Depends(get_current_user), db: Connection = Depends(get_db)
):
    row = check_animal_access(db, user, animal_id, write=True)
    if row["owner_id"] != user.id:
        raise HTTPException(status.HTTP_403_FORBIDDEN, "Only the owner can edit this animal")
    fields = body.model_dump(exclude_unset=True)
    if fields:
        sets = ", ".join(f"{k} = %s" for k in fields)
        try:
            db.execute(f"update animals set {sets} where id = %s", (*fields.values(), animal_id))
        except errors.UniqueViolation:
            raise HTTPException(status.HTTP_409_CONFLICT, "An animal with this tag number already exists")
    return _get(db, animal_id)


@router.delete("/{animal_id}", status_code=status.HTTP_204_NO_CONTENT)
def delete_animal(animal_id: UUID, user: CurrentUser = Depends(get_current_user), db: Connection = Depends(get_db)):
    row = check_animal_access(db, user, animal_id, write=True)
    if row["owner_id"] != user.id:
        raise HTTPException(status.HTTP_403_FORBIDDEN, "Only the owner can delete this animal")
    db.execute("delete from animals where id = %s", (animal_id,))
    return Response(status_code=status.HTTP_204_NO_CONTENT)


@router.post("/{animal_id}/photo")
def upload_photo(
    animal_id: UUID,
    photo: UploadFile = File(...),
    user: CurrentUser = Depends(get_current_user),
    db: Connection = Depends(get_db),
):
    row = check_animal_access(db, user, animal_id, write=True)
    if row["owner_id"] != user.id:
        raise HTTPException(status.HTTP_403_FORBIDDEN, "Only the owner can change the photo")
    path = storage.upload("animal-photos", str(animal_id), photo, storage.IMAGE_TYPES)
    old = db.execute("select photo_path from animals where id = %s", (animal_id,)).fetchone()["photo_path"]
    db.execute("update animals set photo_path = %s where id = %s", (path, animal_id))
    if old:
        storage.delete("animal-photos", [old])
    return _get(db, animal_id)


@router.get("/{animal_id}/records")
def health_record(animal_id: UUID, user: CurrentUser = Depends(get_current_user), db: Connection = Depends(get_db)):
    """Digital health passport: vaccinations, treatments, consultations, lab results and screenings."""
    check_animal_access(db, user, animal_id)
    vaccinations = db.execute(
        "select id, vaccine, given_on, next_due, given_by, notes from vaccinations where animal_id = %s order by given_on desc",
        (animal_id,),
    ).fetchall()
    treatments = db.execute(
        """
        select t.id, t.case_id, t.medicine, t.dosage, t.start_date, t.end_date, t.notes, p.full_name as prescribed_by
        from treatments t left join profiles p on p.id = t.prescribed_by
        where t.animal_id = %s order by t.start_date desc
        """,
        (animal_id,),
    ).fetchall()
    consultations = db.execute(
        """
        select r.id, r.case_id, r.observations, r.diagnosis, r.disease_code, r.advice, r.created_at, p.full_name as vet_name
        from vet_reviews r join cases c on c.id = r.case_id join profiles p on p.id = r.vet_id
        where c.animal_id = %s order by r.created_at desc
        """,
        (animal_id,),
    ).fetchall()
    lab_results = db.execute(
        """
        select lq.id as request_id, lq.case_id, lq.test_type, lq.sample_type, lq.status, res.outcome,
               res.disease_code, res.method, res.details, res.reported_at, lq.created_at as requested_at
        from lab_requests lq join cases c on c.id = lq.case_id
        left join lab_results res on res.request_id = lq.id
        where c.animal_id = %s order by lq.created_at desc
        """,
        (animal_id,),
    ).fetchall()
    screenings = db.execute(
        """
        select id, case_number, status, risk_level, risk_score, confirmed_disease, created_at
        from cases where animal_id = %s order by created_at desc
        """,
        (animal_id,),
    ).fetchall()
    return {
        "animal": _get(db, animal_id),
        "vaccinations": vaccinations,
        "treatments": treatments,
        "consultations": consultations,
        "lab_results": lab_results,
        "screenings": screenings,
    }


@router.post("/{animal_id}/vaccinations", status_code=status.HTTP_201_CREATED)
def add_vaccination(
    animal_id: UUID, body: VaccinationIn, user: CurrentUser = Depends(get_current_user), db: Connection = Depends(get_db)
):
    check_animal_access(db, user, animal_id, write=True)
    return db.execute(
        """
        insert into vaccinations (animal_id, vaccine, given_on, next_due, given_by, notes)
        values (%s, %s, %s, %s, %s, %s)
        returning id, vaccine, given_on, next_due, given_by, notes
        """,
        (animal_id, body.vaccine, body.given_on, body.next_due, body.given_by, body.notes),
    ).fetchone()
