# PashuSetu Backend

FastAPI service. All app and dashboard data goes through it. Login is handled by Supabase Auth;
the backend checks the Supabase token on every request and looks up the user's role.

## Setup

```
cd backend
py -3.12 -m venv .venv
.venv\Scripts\pip install -r requirements.txt
copy .env.example .env      # then fill in the values (see ai/SUPABASE.md)
```

Database setup: see `db/README.md`.

## Run

```
.venv\Scripts\python -m uvicorn app.main:app --reload --port 8000
```

- API docs: http://localhost:8000/docs
- From the Android emulator the backend is at `http://10.0.2.2:8000`

## Test

```
.venv\Scripts\python -m pytest -q
```

`test_screening.py` checks the screening rules. `test_flow.py` runs the whole farmer -> vet -> lab -> officer
flow against the development database with the demo accounts and removes its data afterwards.

## Layout

```
app/
  main.py            app, CORS, routers
  config.py          settings from .env
  db.py              Postgres connection pool
  auth.py            Supabase token check, role guard
  storage.py         Supabase Storage upload and signed URLs
  common.py          access checks shared by routers
  screening/
    rules.py         symptom weights per disease, advice text
    engine.py        preliminary risk assessment
  routers/
    me.py            own profile
    reference.py     symptoms, diseases
    animals.py       animals, photo, health record, vaccinations
    cases.py         submit case, screening, review request, vet review, lab request
    lab.py           lab queue, sample status, results
    surveillance.py  GeoJSON map data, DBSCAN clusters, summary
    alerts.py        early-warning alerts
```

## Endpoints

| Method | Path | Who |
|---|---|---|
| GET, PATCH | /me | any logged-in user |
| GET | /symptoms, /diseases | anyone |
| GET, POST | /animals | farmer (own animals) |
| GET, PATCH, DELETE | /animals/{id} | owner; vets and officers can view |
| POST | /animals/{id}/photo | owner |
| GET | /animals/{id}/records | owner, vet, officer |
| POST | /animals/{id}/vaccinations | owner, vet |
| POST | /cases | farmer: photos + symptoms + voice + GPS, returns screening result |
| GET | /cases | farmer: own; vet: assigned + waiting (`scope=all` for every case); lab: cases with tests; officer: all |
| GET | /cases/{id} | owner, vet, officer, lab (if a test is requested) |
| POST | /cases/{id}/request-review | owner; assigns nearest vet |
| POST | /cases/{id}/reviews | vet: observations, diagnosis, treatment, outcome |
| POST | /cases/{id}/lab-requests | vet |
| GET | /lab/requests, /lab/requests/{id} | lab, vet, officer |
| PATCH | /lab/requests/{id} | lab: sample status |
| POST | /lab/requests/{id}/result | lab: positive result confirms the case |
| GET | /surveillance/cases | officer, vet: GeoJSON |
| GET | /surveillance/clusters | officer, vet: DBSCAN clusters |
| GET | /surveillance/summary | officer, vet: counts for charts |
| GET, POST | /alerts | officer creates; farmers get active alerts covering their location |
| PATCH | /alerts/{id} | officer: deactivate |

## Screening

`rules-v2` (+ `image-v1` when photos are analysed) combines:

- **Symptoms** ticked in the app, scored against weighted signs per disease (`app/screening/rules.py`), plus red flags and duration.
- **Photos**: OpenCV rejects dark, bright, blurry or tiny photos; usable ones go through the ONNX image model
  (`app/models/image_v1.onnx`, healthy / FMD / LSD, trained in `ml/`). A disease seen in a photo at 50 % or more
  is added or strengthened and adds up to 20 points.
- **Voice note**: transcribed with faster-whisper (`app/screening/speech.py`, language hint from the farmer's profile);
  symptoms named in the transcript are added and marked `from_voice`.
- **Health history**: a vaccination for the disease within a year lowers its match by 30 %; a serious check for the
  same animal in the last 30 days adds 5 points.
- **Nearby cases**: high-risk or confirmed cases within 5 km in the last 14 days.

The score maps to low / moderate / high / urgent. Confidence stays at or below 0.6 without usable photos and never
above 0.9. Every result carries a disclaimer that it is preliminary and not a diagnosis. Symptom weights need
veterinarian review.

Speech-to-text model: `WHISPER_MODEL` in `.env` (default `small`; `base` is faster, empty turns it off).
The first voice note downloads the model (about 480 MB) into the Hugging Face cache.
