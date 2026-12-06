"""End-to-end flow against the development database using the seeded demo accounts.

Creates its own animal, case and alert and removes them afterwards.
Skipped when backend/.env or SEED_PASSWORD is missing.
"""

import base64
import os
import uuid

import httpx
import psycopg
import pytest
from fastapi.testclient import TestClient

from app.config import get_settings

PASSWORD = os.environ.get("SEED_PASSWORD")
try:
    settings = get_settings()
except Exception:
    settings = None

pytestmark = pytest.mark.skipif(not (settings and PASSWORD), reason="needs backend/.env with SEED_PASSWORD")

# 1x1 PNG
PNG = base64.b64decode(
    "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg=="
)


def login(email: str) -> dict:
    r = httpx.post(
        f"{settings.auth_issuer}/token?grant_type=password",
        headers={"apikey": settings.supabase_publishable_key},
        json={"email": email, "password": PASSWORD},
        timeout=20,
    )
    r.raise_for_status()
    return {"Authorization": f"Bearer {r.json()['access_token']}"}


@pytest.fixture(scope="module")
def client():
    from app.main import app
    with TestClient(app) as c:
        yield c


@pytest.fixture(scope="module")
def tokens():
    return {role: login(f"{role}@pashusetu.test") for role in ("farmer1", "farmer2", "vet", "lab", "officer")}


def test_requires_login(client):
    assert client.get("/animals").status_code == 401
    assert client.get("/animals", headers={"Authorization": "Bearer nonsense"}).status_code == 401


def test_full_flow(client, tokens):
    farmer, other, vet, lab, officer = (tokens[k] for k in ("farmer1", "farmer2", "vet", "lab", "officer"))
    created_alert = None
    tag = f"TEST-{uuid.uuid4().hex[:8]}"

    me = client.get("/me", headers=farmer).json()
    assert me["role"] == "farmer"

    # Farmer registers an animal
    r = client.post("/animals", headers=farmer, json={"tag_number": tag, "name": "Test cow", "breed": "Gir", "sex": "female"})
    assert r.status_code == 201, r.text
    animal_id = r.json()["id"]

    try:
        # Other farmers and lab cannot see it; vets can
        assert client.get(f"/animals/{animal_id}", headers=other).status_code == 403
        assert client.get(f"/animals/{animal_id}", headers=lab).status_code == 403
        assert client.get(f"/animals/{animal_id}", headers=vet).status_code == 200

        # Farmers cannot use vet or officer endpoints
        assert client.get("/surveillance/cases", headers=farmer).status_code == 403
        assert client.post("/alerts", headers=farmer, json={}).status_code in (403, 422)

        # Submit a case with a photo and symptoms near the seeded Haveri cluster
        r = client.post(
            "/cases",
            headers=farmer,
            data={
                "animal_id": animal_id,
                "symptoms": "skin_nodules,high_fever,swollen_lymph",
                "duration": "3-5 days",
                "lat": "14.822",
                "lon": "75.417",
                "photo_areas": "skin",
            },
            files=[("photos", ("skin.png", PNG, "image/png"))],
        )
        assert r.status_code == 201, r.text
        case = r.json()
        case_id = case["id"]
        assert case["status"] == "screened"
        assert case["ai_result"]["suspected"][0]["disease"] == "lsd"
        assert "not a diagnosis" in case["ai_result"]["disclaimer"]
        assert len(case["photos"]) == 1 and case["photos"][0]["url"].startswith("http")
        assert any("nearby_cases" in f for f in case["ai_result"]["symptom_findings"])

        # Unknown symptom code is rejected
        bad = client.post("/cases", headers=farmer, data={"animal_id": animal_id, "symptoms": "flying"})
        assert bad.status_code == 422

        # Farmer requests vet review; nearest vet is assigned
        r = client.post(f"/cases/{case_id}/request-review", headers=farmer)
        assert r.status_code == 200, r.text
        assert r.json()["status"] == "vet_review"
        assert r.json()["assigned_vet_name"]

        # Vet sees it in their queue, reviews it and orders a lab test
        queue = client.get("/cases", headers=vet).json()
        assert any(c["id"] == case_id for c in queue)
        r = client.post(
            f"/cases/{case_id}/reviews",
            headers=vet,
            json={
                "observations": "Multiple firm skin nodules on neck and flank, temperature 104F.",
                "diagnosis": "Suspected lumpy skin disease",
                "disease_code": "lsd",
                "agrees_with_ai": True,
                "treatments": [{"medicine": "Meloxicam", "dosage": "0.5 mg/kg once daily", "days": 3}],
            },
        )
        assert r.status_code == 201, r.text
        r = client.post(
            f"/cases/{case_id}/lab-requests",
            headers=vet,
            json={"test_type": "PCR", "sample_type": "Skin nodule biopsy", "suspected_disease": "lsd"},
        )
        assert r.status_code == 201, r.text
        assert r.json()["status"] == "lab_pending"
        request_id = r.json()["lab_requests"][0]["id"]

        # Lab processes the sample and reports a positive result
        assert client.patch(f"/lab/requests/{request_id}", headers=lab, json={"status": "received", "sample_id": "S-1"}).status_code == 200
        assert client.get(f"/cases/{case_id}", headers=lab).status_code == 200
        r = client.post(f"/lab/requests/{request_id}/result", headers=lab, json={"outcome": "positive", "method": "Real-time PCR"})
        assert r.status_code == 201, r.text
        case = client.get(f"/cases/{case_id}", headers=farmer).json()
        assert case["status"] == "confirmed" and case["confirmed_disease"] == "lsd"

        # Health record shows the consultation, treatment and lab result
        rec = client.get(f"/animals/{animal_id}/records", headers=farmer).json()
        assert rec["consultations"] and rec["treatments"] and rec["lab_results"][0]["outcome"] == "positive"

        # Officer sees the case on the map and the Haveri cluster
        geo = client.get("/surveillance/cases", headers=officer).json()
        assert any(f["properties"]["id"] == case_id for f in geo["features"])
        clusters = client.get("/surveillance/clusters", headers=officer, params={"radius_m": 8000, "min_cases": 3}).json()
        assert any(case_id in c["case_ids"] for c in clusters)

        # Officer issues an alert; farmer in the area receives it, but only when active
        r = client.post(
            "/alerts",
            headers=officer,
            json={"title": "Test alert", "message": "Lumpy skin disease confirmed nearby.", "disease_code": "lsd",
                  "lat": 14.80, "lon": 75.41, "radius_m": 10000},
        )
        assert r.status_code == 201, r.text
        created_alert = r.json()["id"]
        assert any(a["id"] == created_alert for a in client.get("/alerts", headers=farmer).json())
        client.patch(f"/alerts/{created_alert}", headers=officer, json={"active": False})
        assert not any(a["id"] == created_alert for a in client.get("/alerts", headers=farmer).json())
    finally:
        paths = []
        with psycopg.connect(settings.database_url) as conn:
            paths = [r[0] for r in conn.execute(
                "select storage_path from case_photos p join cases c on c.id = p.case_id where c.animal_id = %s",
                (animal_id,),
            )]
            conn.execute("delete from animals where id = %s", (animal_id,))
            if created_alert:
                conn.execute("delete from alerts where id = %s", (created_alert,))
        from app import storage
        storage.delete("case-photos", paths)
