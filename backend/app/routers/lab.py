from typing import Annotated, Literal
from uuid import UUID

from fastapi import APIRouter, Depends, HTTPException, Query, status
from psycopg import Connection
from pydantic import BaseModel, Field

from ..auth import CurrentUser, require_roles
from ..common import not_found
from ..db import get_db

router = APIRouter(prefix="/lab", tags=["laboratory"])

REQUEST_SQL = """
    select q.id, q.case_id, c.case_number, q.test_type, q.sample_type, q.suspected_disease, q.status,
           q.sample_id, q.notes, q.created_at, q.updated_at,
           rv.full_name as requested_by_name,
           a.species, a.breed, a.tag_number, f.village, f.district,
           res.outcome, res.disease_code as result_disease, res.method, res.details, res.reported_at
    from lab_requests q
    join cases c on c.id = q.case_id
    join animals a on a.id = c.animal_id
    join profiles f on f.id = c.farmer_id
    join profiles rv on rv.id = q.requested_by
    left join lab_results res on res.request_id = q.id
"""


@router.get("/requests")
def list_requests(
    status_filter: Annotated[str | None, Query(alias="status")] = None,
    limit: Annotated[int, Query(ge=1, le=200)] = 100,
    user: CurrentUser = Depends(require_roles("lab", "veterinarian", "officer")),
    db: Connection = Depends(get_db),
):
    sql, params = REQUEST_SQL, []
    if status_filter:
        sql += " where q.status = %s"
        params.append(status_filter)
    sql += (" order by case q.status when 'requested' then 0 when 'sample_collected' then 1 when 'received' then 2"
            " when 'testing' then 3 else 4 end, q.created_at limit %s")
    params.append(limit)
    return db.execute(sql, params).fetchall()


def _get(db: Connection, request_id: UUID) -> dict:
    row = db.execute(REQUEST_SQL + " where q.id = %s", (request_id,)).fetchone()
    if row is None:
        raise not_found("Lab request")
    return row


@router.get("/requests/{request_id}")
def get_request(
    request_id: UUID,
    user: CurrentUser = Depends(require_roles("lab", "veterinarian", "officer")),
    db: Connection = Depends(get_db),
):
    return _get(db, request_id)


class RequestUpdate(BaseModel):
    status: Literal["sample_collected", "received", "testing", "rejected"] | None = None
    sample_id: str | None = Field(None, max_length=60)
    notes: str | None = Field(None, max_length=1000)


@router.patch("/requests/{request_id}")
def update_request(
    request_id: UUID, body: RequestUpdate,
    user: CurrentUser = Depends(require_roles("lab")),
    db: Connection = Depends(get_db),
):
    current = _get(db, request_id)
    if current["status"] in ("completed", "rejected"):
        raise HTTPException(status.HTTP_409_CONFLICT, "This request is already finished")
    fields = body.model_dump(exclude_unset=True)
    if fields:
        sets = ", ".join(f"{k} = %s" for k in fields)
        db.execute(
            f"update lab_requests set {sets}, lab_user_id = %s where id = %s", (*fields.values(), user.id, request_id)
        )
    if body.status == "rejected":
        _reopen_case_if_idle(db, current["case_id"])
    return _get(db, request_id)


class ResultIn(BaseModel):
    outcome: Literal["positive", "negative", "inconclusive"]
    disease_code: str | None = None
    method: str | None = Field(None, max_length=120)
    details: str | None = Field(None, max_length=4000)


def _reopen_case_if_idle(db: Connection, case_id: UUID) -> None:
    """When no lab work is pending, hand the case back to the vet."""
    db.execute(
        """
        update cases set status = 'vet_review'
        where id = %s and status = 'lab_pending'
          and not exists (select 1 from lab_requests where case_id = %s and status not in ('completed', 'rejected'))
        """,
        (case_id, case_id),
    )


@router.post("/requests/{request_id}/result", status_code=status.HTTP_201_CREATED)
def submit_result(
    request_id: UUID, body: ResultIn,
    user: CurrentUser = Depends(require_roles("lab")),
    db: Connection = Depends(get_db),
):
    current = _get(db, request_id)
    if current["status"] in ("completed", "rejected"):
        raise HTTPException(status.HTTP_409_CONFLICT, "This request is already finished")
    disease = body.disease_code or current["suspected_disease"]
    if body.outcome == "positive" and not disease:
        raise HTTPException(status.HTTP_422_UNPROCESSABLE_CONTENT, "disease_code is required for a positive result")
    if disease and not db.execute("select 1 from diseases where code = %s", (disease,)).fetchone():
        raise HTTPException(status.HTTP_422_UNPROCESSABLE_CONTENT, "Unknown disease code")

    db.execute(
        """
        insert into lab_results (request_id, disease_code, outcome, method, details, reported_by)
        values (%s, %s, %s, %s, %s, %s)
        """,
        (request_id, disease, body.outcome, body.method, body.details, user.id),
    )
    db.execute("update lab_requests set status = 'completed', lab_user_id = %s where id = %s", (user.id, request_id))

    if body.outcome == "positive":
        db.execute(
            "update cases set status = 'confirmed', confirmed_disease = %s where id = %s and status <> 'closed'",
            (disease, current["case_id"]),
        )
    else:
        _reopen_case_if_idle(db, current["case_id"])
    return _get(db, request_id)
