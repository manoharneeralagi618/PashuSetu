import json
from typing import Annotated, Literal
from uuid import UUID

from fastapi import APIRouter, Depends, File, Form, HTTPException, Query, UploadFile, status
from psycopg import Connection
from pydantic import BaseModel, Field, model_validator

from .. import storage
from ..auth import CurrentUser, get_current_user, require_roles
from ..common import LAT_LON_SQL, POINT_SQL, check_animal_access, check_case_access, in_india, not_found
from ..config import get_settings
from ..db import get_db
from ..screening import speech, vision
from ..screening.engine import ScreeningInput, Vaccination, assess

router = APIRouter(prefix="/cases", tags=["cases"])

BODY_AREAS = {"mouth", "skin", "eyes", "hooves", "other"}
MAX_PHOTOS = 6

CASE_LIST_SQL = f"""
    select c.id, c.case_number, c.status, c.risk_level, c.risk_score, c.confirmed_disease, c.created_at, c.updated_at,
           c.assigned_vet_id, v.full_name as assigned_vet_name,
           a.id as animal_id, a.name as animal_name, a.tag_number, a.species, a.breed,
           f.full_name as farmer_name, f.village, f.district,
           {LAT_LON_SQL.format(col='c.location')},
           (select r.suspected from ai_results r where r.case_id = c.id order by r.created_at desc limit 1) as suspected
    from cases c
    join animals a on a.id = c.animal_id
    join profiles f on f.id = c.farmer_id
    left join profiles v on v.id = c.assigned_vet_id
"""


def _split(raw: list[str]) -> list[str]:
    """Accept repeated form fields or one comma-separated field, keeping order."""
    out = []
    for item in raw:
        out.extend(c.strip() for c in item.split(",") if c.strip())
    return out


def case_detail(db: Connection, case_id: UUID, user: CurrentUser) -> dict:
    case = db.execute(CASE_LIST_SQL + " where c.id = %s", (case_id,)).fetchone()
    if case is None:
        raise not_found("Case")
    extra = db.execute(
        "select symptom_duration, notes, voice_path, voice_transcript, farmer_id from cases where id = %s", (case_id,)
    ).fetchone()
    case.update({k: extra[k] for k in ("symptom_duration", "notes", "voice_transcript")})

    if user.role != "farmer":
        case["farmer_phone"] = db.execute("select phone from profiles where id = %s", (extra["farmer_id"],)).fetchone()["phone"]

    photos = db.execute(
        "select id, body_area, storage_path from case_photos where case_id = %s order by created_at", (case_id,)
    ).fetchall()
    urls = storage.signed_urls("case-photos", [p["storage_path"] for p in photos])
    case["photos"] = [{"id": p["id"], "body_area": p["body_area"], "url": urls.get(p["storage_path"])} for p in photos]

    case["voice_url"] = None
    if extra["voice_path"]:
        case["voice_url"] = storage.signed_urls("voice-notes", [extra["voice_path"]]).get(extra["voice_path"])

    case["symptoms"] = db.execute(
        """
        select s.code, s.name_en, s.name_kn, s.name_hi, s.is_red_flag
        from case_symptoms cs join symptoms s on s.code = cs.symptom_code
        where cs.case_id = %s order by s.sort_order
        """,
        (case_id,),
    ).fetchall()
    case["ai_result"] = db.execute(
        """
        select model_version, risk_level, risk_score, confidence, suspected, image_findings, symptom_findings,
               advice, created_at
        from ai_results where case_id = %s order by created_at desc limit 1
        """,
        (case_id,),
    ).fetchone()
    if case["ai_result"]:
        from ..screening.rules import DISCLAIMER
        case["ai_result"]["disclaimer"] = DISCLAIMER

    case["reviews"] = db.execute(
        """
        select r.id, r.observations, r.diagnosis, r.disease_code, r.advice, r.agrees_with_ai, r.created_at,
               p.full_name as vet_name
        from vet_reviews r join profiles p on p.id = r.vet_id
        where r.case_id = %s order by r.created_at
        """,
        (case_id,),
    ).fetchall()
    case["treatments"] = db.execute(
        "select id, medicine, dosage, start_date, end_date, notes from treatments where case_id = %s order by start_date",
        (case_id,),
    ).fetchall()
    case["lab_requests"] = db.execute(
        """
        select q.id, q.test_type, q.sample_type, q.suspected_disease, q.status, q.sample_id, q.notes, q.created_at,
               res.outcome, res.disease_code as result_disease, res.method, res.details, res.reported_at
        from lab_requests q left join lab_results res on res.request_id = q.id
        where q.case_id = %s order by q.created_at
        """,
        (case_id,),
    ).fetchall()
    return case


@router.post("", status_code=status.HTTP_201_CREATED)
def create_case(
    animal_id: Annotated[UUID, Form()],
    symptoms: Annotated[list[str], Form()] = [],
    duration: Annotated[str | None, Form(max_length=40)] = None,
    notes: Annotated[str | None, Form(max_length=2000)] = None,
    lat: Annotated[float | None, Form(ge=-90, le=90)] = None,
    lon: Annotated[float | None, Form(ge=-180, le=180)] = None,
    photo_areas: Annotated[list[str], Form()] = [],
    photos: Annotated[list[UploadFile], File()] = [],
    voice: Annotated[UploadFile | None, File()] = None,
    user: CurrentUser = Depends(require_roles("farmer")),
    db: Connection = Depends(get_db),
):
    """Farmer submits photos, symptoms and an optional voice note. Returns the case with its screening result."""
    animal = check_animal_access(db, user, animal_id, write=True)
    if animal["owner_id"] != user.id:
        raise HTTPException(status.HTTP_403_FORBIDDEN, "You can only report your own animals")

    codes = set(_split(symptoms))
    known = {r["code"]: r["is_red_flag"] for r in db.execute("select code, is_red_flag from symptoms").fetchall()}
    unknown = codes - known.keys()
    if unknown:
        raise HTTPException(status.HTTP_422_UNPROCESSABLE_CONTENT, f"Unknown symptom codes: {', '.join(sorted(unknown))}")

    photos = [p for p in photos if p.filename]
    if len(photos) > MAX_PHOTOS:
        raise HTTPException(status.HTTP_422_UNPROCESSABLE_CONTENT, f"At most {MAX_PHOTOS} photos")
    areas = _split(photo_areas)
    areas = areas[: len(photos)] + ["other"] * (len(photos) - len(areas))
    if any(a not in BODY_AREAS for a in areas):
        raise HTTPException(status.HTTP_422_UNPROCESSABLE_CONTENT, f"Photo areas must be one of {sorted(BODY_AREAS)}")
    if not codes and not photos and not (voice and voice.filename):
        raise HTTPException(status.HTTP_422_UNPROCESSABLE_CONTENT, "Add at least one symptom, photo or voice note")

    # Fall back to the farmer's saved location if the phone did not send GPS or sent a point outside India.
    if not in_india(lat, lon):
        saved = db.execute(
            f"select {LAT_LON_SQL.format(col='location')} from profiles where id = %s", (user.id,)
        ).fetchone()
        lat, lon = saved["lat"], saved["lon"]

    case = db.execute(
        f"""
        insert into cases (animal_id, farmer_id, symptom_duration, notes, location)
        values (%s, %s, %s, %s, {POINT_SQL if lat is not None else 'null'})
        returning id
        """,
        (animal_id, user.id, duration, notes, *((lon, lat) if lat is not None else ())),
    ).fetchone()
    case_id = case["id"]

    for code in codes:
        db.execute("insert into case_symptoms (case_id, symptom_code) values (%s, %s)", (case_id, code))

    stored: list[tuple[str, str]] = []
    image_findings: list[dict] = []
    voice_bytes: bytes | None = None
    try:
        for photo, area in zip(photos, areas):
            data = photo.file.read()
            photo.file.seek(0)
            path = storage.upload("case-photos", str(case_id), photo, storage.IMAGE_TYPES)
            image_findings.append(vision.analyse(data, area))
            stored.append(("case-photos", path))
            db.execute(
                "insert into case_photos (case_id, body_area, storage_path) values (%s, %s, %s)", (case_id, area, path)
            )
        if voice and voice.filename:
            voice_bytes = voice.file.read()
            voice.file.seek(0)
            path = storage.upload("voice-notes", str(case_id), voice, storage.AUDIO_TYPES)
            stored.append(("voice-notes", path))
            db.execute("update cases set voice_path = %s where id = %s", (path, case_id))
    except Exception:
        for bucket, path in stored:
            storage.delete(bucket, [path])
        raise

    settings = get_settings()
    nearby = 0
    if lat is not None:
        nearby = db.execute(
            f"""
            select count(*) as n from cases
            where id <> %s
              and created_at > now() - make_interval(days => %s)
              and (risk_level in ('high', 'urgent') or status = 'confirmed')
              and extensions.st_dwithin(location, {POINT_SQL}, %s)
            """,
            (case_id, settings.nearby_days, lon, lat, settings.nearby_radius_m),
        ).fetchone()["n"]

    # Voice note: transcribe and pick up symptoms the farmer mentioned.
    voice_codes: set[str] = set()
    if voice_bytes:
        language = db.execute("select language from profiles where id = %s", (user.id,)).fetchone()["language"]
        suffix = (voice.filename or "audio.m4a").rsplit(".", 1)[-1].lower()[:5] or "m4a"
        transcript = speech.transcribe(voice_bytes, suffix, language)
        if transcript:
            db.execute("update cases set voice_transcript = %s where id = %s", (transcript, case_id))
            voice_codes = speech.match_symptoms(transcript, set(known)) - codes
            for code in voice_codes:
                db.execute("insert into case_symptoms (case_id, symptom_code) values (%s, %s)", (case_id, code))

    # Health history of this animal.
    vaccinations = [
        Vaccination(r["vaccine"], r["given_on"])
        for r in db.execute("select vaccine, given_on from vaccinations where animal_id = %s", (animal_id,)).fetchall()
    ]
    recent = db.execute(
        """
        select count(*) as n from cases
        where animal_id = %s and id <> %s and created_at > now() - interval '30 days'
          and (risk_level in ('high', 'urgent') or status = 'confirmed')
        """,
        (animal_id, case_id),
    ).fetchone()["n"]

    result = assess(ScreeningInput(
        symptom_codes=codes,
        red_flag_codes={c for c, red in known.items() if red},
        duration=duration,
        nearby_cases=nearby,
        image_findings=image_findings,
        voice_codes=voice_codes,
        vaccinations=vaccinations,
        recent_animal_cases=recent,
        image_model=vision.model_version(),
    ))
    db.execute(
        """
        insert into ai_results (case_id, model_version, risk_level, risk_score, confidence, suspected,
                                image_findings, symptom_findings, advice)
        values (%s, %s, %s, %s, %s, %s, %s, %s, %s)
        """,
        (case_id, result.model_version, result.risk_level, result.risk_score, result.confidence,
         json.dumps(result.suspected), json.dumps(result.image_findings), json.dumps(result.symptom_findings),
         result.advice),
    )
    db.execute(
        "update cases set status = 'screened', risk_level = %s, risk_score = %s where id = %s",
        (result.risk_level, result.risk_score, case_id),
    )
    return case_detail(db, case_id, user)


@router.get("")
def list_cases(
    status_filter: Annotated[str | None, Query(alias="status")] = None,
    scope: Literal["mine", "all"] = "mine",
    limit: Annotated[int, Query(ge=1, le=200)] = 50,
    user: CurrentUser = Depends(get_current_user),
    db: Connection = Depends(get_db),
):
    where, params = [], []
    if user.role == "farmer":
        where.append("c.farmer_id = %s")
        params.append(user.id)
    elif user.role == "veterinarian" and scope == "mine":
        where.append("(c.assigned_vet_id = %s or (c.assigned_vet_id is null and c.status = 'vet_review'))")
        params.append(user.id)
    elif user.role == "lab":
        where.append("exists (select 1 from lab_requests q where q.case_id = c.id)")
    if status_filter:
        where.append("c.status = %s")
        params.append(status_filter)

    sql = CASE_LIST_SQL
    if where:
        sql += " where " + " and ".join(where)
    # Professionals see the riskiest cases first; farmers see newest first.
    if user.role == "farmer":
        sql += " order by c.created_at desc"
    else:
        sql += (" order by case c.risk_level when 'urgent' then 0 when 'high' then 1 when 'moderate' then 2"
                " when 'low' then 3 else 4 end, c.created_at desc")
    sql += " limit %s"
    params.append(limit)
    return db.execute(sql, params).fetchall()


@router.get("/{case_id}")
def get_case(case_id: UUID, user: CurrentUser = Depends(get_current_user), db: Connection = Depends(get_db)):
    check_case_access(db, user, case_id)
    return case_detail(db, case_id, user)


@router.post("/{case_id}/request-review")
def request_review(case_id: UUID, user: CurrentUser = Depends(require_roles("farmer")), db: Connection = Depends(get_db)):
    """Send the case to the nearest veterinarian."""
    case = check_case_access(db, user, case_id)
    if case["status"] not in ("submitted", "screened"):
        raise HTTPException(status.HTTP_409_CONFLICT, "A review has already been requested for this case")
    vet = db.execute(
        """
        select v.id from profiles v, cases c
        where c.id = %s and v.role = 'veterinarian'
        order by case when c.location is null or v.location is null then 1 else 0 end,
                 extensions.st_distance(v.location, c.location)
        limit 1
        """,
        (case_id,),
    ).fetchone()
    db.execute(
        "update cases set status = 'vet_review', assigned_vet_id = %s where id = %s",
        (vet["id"] if vet else None, case_id),
    )
    return case_detail(db, case_id, user)


class TreatmentIn(BaseModel):
    medicine: str = Field(..., min_length=1, max_length=200)
    dosage: str | None = Field(None, max_length=200)
    days: int | None = Field(None, ge=1, le=365)
    notes: str | None = Field(None, max_length=500)


class ReviewIn(BaseModel):
    observations: str = Field(..., min_length=3, max_length=4000)
    diagnosis: str | None = Field(None, max_length=500)
    disease_code: str | None = None
    advice: str | None = Field(None, max_length=2000)
    agrees_with_ai: bool | None = None
    treatments: list[TreatmentIn] = []
    outcome: Literal["keep_open", "confirmed", "closed"] = "keep_open"

    @model_validator(mode="after")
    def confirmed_needs_disease(self):
        if self.outcome == "confirmed" and not self.disease_code:
            raise ValueError("disease_code is required when confirming a case")
        return self


@router.post("/{case_id}/reviews", status_code=status.HTTP_201_CREATED)
def add_review(
    case_id: UUID, body: ReviewIn,
    user: CurrentUser = Depends(require_roles("veterinarian")),
    db: Connection = Depends(get_db),
):
    case = check_case_access(db, user, case_id)
    if case["status"] == "closed":
        raise HTTPException(status.HTTP_409_CONFLICT, "Case is closed")
    if body.disease_code and not db.execute("select 1 from diseases where code = %s", (body.disease_code,)).fetchone():
        raise HTTPException(status.HTTP_422_UNPROCESSABLE_CONTENT, "Unknown disease code")

    db.execute(
        """
        insert into vet_reviews (case_id, vet_id, observations, diagnosis, disease_code, advice, agrees_with_ai)
        values (%s, %s, %s, %s, %s, %s, %s)
        """,
        (case_id, user.id, body.observations, body.diagnosis, body.disease_code, body.advice, body.agrees_with_ai),
    )
    for t in body.treatments:
        db.execute(
            """
            insert into treatments (animal_id, case_id, prescribed_by, medicine, dosage, end_date, notes)
            values (%s, %s, %s, %s, %s, case when %s::int is null then null else current_date + %s::int end, %s)
            """,
            (case["animal_id"], case_id, user.id, t.medicine, t.dosage, t.days, t.days, t.notes),
        )

    new_status = {"confirmed": "confirmed", "closed": "closed"}.get(body.outcome)
    if new_status is None and case["status"] in ("submitted", "screened"):
        new_status = "vet_review"
    db.execute(
        """
        update cases set assigned_vet_id = coalesce(assigned_vet_id, %s),
                         status = coalesce(%s::case_status, status),
                         confirmed_disease = case when %s::text = 'confirmed' then %s::text else confirmed_disease end
        where id = %s
        """,
        (user.id, new_status, body.outcome, body.disease_code, case_id),
    )
    return case_detail(db, case_id, user)


class LabRequestIn(BaseModel):
    test_type: str = Field(..., min_length=2, max_length=120)
    sample_type: str = Field(..., min_length=2, max_length=120)
    suspected_disease: str | None = None
    notes: str | None = Field(None, max_length=1000)


@router.post("/{case_id}/lab-requests", status_code=status.HTTP_201_CREATED)
def request_lab_test(
    case_id: UUID, body: LabRequestIn,
    user: CurrentUser = Depends(require_roles("veterinarian")),
    db: Connection = Depends(get_db),
):
    case = check_case_access(db, user, case_id)
    if case["status"] == "closed":
        raise HTTPException(status.HTTP_409_CONFLICT, "Case is closed")
    if body.suspected_disease and not db.execute(
        "select 1 from diseases where code = %s", (body.suspected_disease,)
    ).fetchone():
        raise HTTPException(status.HTTP_422_UNPROCESSABLE_CONTENT, "Unknown disease code")
    db.execute(
        """
        insert into lab_requests (case_id, requested_by, test_type, sample_type, suspected_disease, notes)
        values (%s, %s, %s, %s, %s, %s)
        """,
        (case_id, user.id, body.test_type, body.sample_type, body.suspected_disease, body.notes),
    )
    db.execute(
        "update cases set status = 'lab_pending', assigned_vet_id = coalesce(assigned_vet_id, %s) where id = %s",
        (user.id, case_id),
    )
    return case_detail(db, case_id, user)
