"""Geographic view of cases for veterinarians and animal-husbandry officers."""

from typing import Annotated

from fastapi import APIRouter, Depends, Query
from psycopg import Connection

from ..auth import CurrentUser, require_roles
from ..db import get_db

router = APIRouter(prefix="/surveillance", tags=["surveillance"])

# UTM zone 43N gives distances in metres for Karnataka and most of south and west India.
METRIC_SRID = 32643


def _filters(days: int, disease: str | None, statuses: list[str] | None, min_risk: str | None):
    where = ["c.location is not null", "c.created_at > now() - make_interval(days => %s)"]
    params: list = [days]
    if disease:
        where.append(
            "(c.confirmed_disease = %s or exists (select 1 from ai_results r where r.case_id = c.id"
            " and r.suspected @> jsonb_build_array(jsonb_build_object('disease', %s::text))))"
        )
        params += [disease, disease]
    if statuses:
        where.append("c.status = any(%s::case_status[])")
        params.append(statuses)
    if min_risk:
        levels = ["low", "moderate", "high", "urgent"]
        where.append("(c.risk_level = any(%s::risk_level[]) or c.status = 'confirmed')")
        params.append(levels[levels.index(min_risk):] if min_risk in levels else levels)
    return " and ".join(where), params


@router.get("/cases")
def cases_geojson(
    days: Annotated[int, Query(ge=1, le=365)] = 30,
    disease: str | None = None,
    status: Annotated[list[str] | None, Query()] = None,
    min_risk: str | None = None,
    user: CurrentUser = Depends(require_roles("officer", "veterinarian")),
    db: Connection = Depends(get_db),
):
    """Cases as a GeoJSON FeatureCollection for the map."""
    where, params = _filters(days, disease, status, min_risk)
    rows = db.execute(
        f"""
        select c.id, c.case_number, c.status, c.risk_level, c.risk_score, c.confirmed_disease, c.created_at,
               a.species, f.village, f.district,
               (select r.suspected -> 0 ->> 'disease' from ai_results r where r.case_id = c.id
                order by r.created_at desc limit 1) as top_suspected,
               extensions.st_x(c.location::extensions.geometry) as lon,
               extensions.st_y(c.location::extensions.geometry) as lat
        from cases c join animals a on a.id = c.animal_id join profiles f on f.id = c.farmer_id
        where {where}
        order by c.created_at desc
        """,
        params,
    ).fetchall()
    return {
        "type": "FeatureCollection",
        "features": [
            {
                "type": "Feature",
                "geometry": {"type": "Point", "coordinates": [r.pop("lon"), r.pop("lat")]},
                "properties": r,
            }
            for r in rows
        ],
    }


@router.get("/clusters")
def clusters(
    days: Annotated[int, Query(ge=1, le=90)] = 14,
    radius_m: Annotated[int, Query(ge=500, le=50000)] = 5000,
    min_cases: Annotated[int, Query(ge=2, le=50)] = 3,
    disease: str | None = None,
    user: CurrentUser = Depends(require_roles("officer", "veterinarian")),
    db: Connection = Depends(get_db),
):
    """Group nearby suspected or confirmed cases with DBSCAN. Each group is a potential outbreak cluster."""
    where, params = _filters(days, disease, None, "high")
    rows = db.execute(
        f"""
        with pts as (
            select c.id, c.case_number, c.status, c.confirmed_disease, c.created_at,
                   (select r.suspected -> 0 ->> 'disease' from ai_results r where r.case_id = c.id
                    order by r.created_at desc limit 1) as top_suspected,
                   extensions.st_transform(c.location::extensions.geometry, {METRIC_SRID}) as geom
            from cases c
            where {where}
        ),
        grouped as (
            select *, extensions.st_clusterdbscan(geom, eps => %s, minpoints => %s) over () as cluster_id
            from pts
        ),
        centers as (
            select cluster_id, extensions.st_centroid(extensions.st_collect(geom)) as center
            from grouped where cluster_id is not null
            group by cluster_id
        )
        select g.cluster_id,
               count(*) as case_count,
               count(*) filter (where g.status = 'confirmed') as confirmed_count,
               min(g.created_at) as first_case_at,
               max(g.created_at) as last_case_at,
               array_agg(g.id) as case_ids,
               array_agg(distinct coalesce(g.confirmed_disease, g.top_suspected))
                   filter (where coalesce(g.confirmed_disease, g.top_suspected) is not null) as diseases,
               extensions.st_x(extensions.st_transform(ct.center, 4326)) as lon,
               extensions.st_y(extensions.st_transform(ct.center, 4326)) as lat,
               greatest(round(max(extensions.st_distance(g.geom, ct.center)))::int, 500) as radius_m
        from grouped g join centers ct on ct.cluster_id = g.cluster_id
        group by g.cluster_id, ct.center
        order by count(*) desc
        """,
        (*params, radius_m, min_cases),
    ).fetchall()
    return rows


@router.get("/summary")
def summary(
    days: Annotated[int, Query(ge=1, le=365)] = 30,
    user: CurrentUser = Depends(require_roles("officer", "veterinarian")),
    db: Connection = Depends(get_db),
):
    since = "created_at > now() - make_interval(days => %s)"
    by_status = db.execute(
        f"select status, count(*) as n from cases where {since} group by status", (days,)
    ).fetchall()
    by_risk = db.execute(
        f"select risk_level, count(*) as n from cases where {since} and risk_level is not null group by risk_level",
        (days,),
    ).fetchall()
    by_disease = db.execute(
        f"""
        select confirmed_disease as disease, count(*) as n from cases
        where {since} and confirmed_disease is not null group by confirmed_disease order by n desc
        """,
        (days,),
    ).fetchall()
    per_day = db.execute(
        f"""
        select date_trunc('day', created_at)::date as day, count(*) as n,
               count(*) filter (where risk_level in ('high', 'urgent')) as high_risk
        from cases where {since} group by 1 order by 1
        """,
        (days,),
    ).fetchall()
    return {"by_status": by_status, "by_risk": by_risk, "by_disease": by_disease, "per_day": per_day}
