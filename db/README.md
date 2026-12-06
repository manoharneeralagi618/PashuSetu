# Database

Supabase Postgres 17 + PostGIS. Connection settings come from `backend/.env`.

Run from the repo root with the backend virtual environment:

```
backend\.venv\Scripts\python db\migrate.py            # apply new migrations
backend\.venv\Scripts\python db\migrate.py --status   # list applied / pending
backend\.venv\Scripts\python db\seed_demo.py          # demo users and sample data
```

## Migrations
- `001_init.sql` - PostGIS, tables, triggers, row-level security, storage buckets
- `002_reference_data.sql` - diseases and symptoms (English, Kannada, Hindi)

Add new changes as a new numbered file. Never edit a file that has already been applied.

## Tables
| Table | Purpose |
|---|---|
| profiles | one row per login, holds role (farmer, veterinarian, lab, officer, admin) and location |
| animals | livestock owned by a farmer |
| vaccinations, treatments | animal health record |
| cases | a screening request for one animal, with GPS point and status |
| case_photos, case_symptoms | photos and symptoms attached to a case |
| ai_results | preliminary screening output (risk level, score, confidence, suspected diseases) |
| vet_reviews | veterinarian observations; doubles as the consultation record |
| lab_requests, lab_results | lab test workflow |
| alerts | early-warning messages for a circular area |
| diseases, symptoms | reference lists |

Row-level security is on for every table with no policies, so the public Data API cannot read or write anything. All access goes through the FastAPI backend.

New sign-ups always get the `farmer` role. Other roles are set by an admin (or the seed script).

## Demo accounts
`farmer1@pashusetu.test`, `farmer2@pashusetu.test`, `vet@pashusetu.test`, `lab@pashusetu.test`, `officer@pashusetu.test`.
Password is `SEED_PASSWORD` in `backend/.env`.
