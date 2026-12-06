from fastapi import APIRouter, Depends
from psycopg import Connection

from ..db import get_db

router = APIRouter(tags=["reference"])


@router.get("/symptoms")
def list_symptoms(db: Connection = Depends(get_db)):
    return db.execute(
        "select code, name_en, name_kn, name_hi, category, is_red_flag from symptoms order by sort_order"
    ).fetchall()


@router.get("/diseases")
def list_diseases(db: Connection = Depends(get_db)):
    return db.execute("select code, name_en, name_kn, name_hi, notifiable from diseases order by name_en").fetchall()
