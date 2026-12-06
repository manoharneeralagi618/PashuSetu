# PashuSetu

AI-assisted multimodal livestock health monitoring and disease early-warning system.
Mini-project BCS586, Group 09, Department of CSE, Acharya Institute of Technology (2026-27). Guide: Prof. Bhavyashree.

Farmers photograph a sick animal, tick symptoms or record a voice note in Kannada, Hindi or English, and get a
preliminary risk assessment. Veterinarians review cases and request laboratory tests, laboratories confirm them,
and animal husbandry officers see outbreaks on a map and alert farmers in the affected area.

| Folder | What it is |
|---|---|
| `mobile/` | Flutter farmer app (Android), English / Kannada / Hindi, offline capture |
| `web/` | Next.js dashboard for veterinarians, laboratories and officers |
| `backend/` | FastAPI service: auth, animals, cases, screening, lab, surveillance, alerts |
| `db/` | PostgreSQL + PostGIS migrations and demo seed (Supabase) |
| `ml/` | Image model training (PyTorch + OpenCV), results in `ml/results/` |
| `doc/` | Synopsis |

## Tech stack

Flutter / Dart, Next.js 16 / React 19 / TypeScript, Python 3.12 / FastAPI, PostgreSQL 17 + PostGIS (Supabase),
Supabase Auth and Storage, PyTorch, OpenCV, ONNX Runtime, faster-whisper, Leaflet + OpenStreetMap.

## Setup (first time)

1. Supabase project with PostGIS; copy `backend/.env.example` to `backend/.env` and fill it (see `backend/README.md`).
2. Backend environment and database:
   ```
   cd backend
   py -3.12 -m venv .venv
   .venv\Scripts\pip install -r requirements.txt
   cd ..
   backend\.venv\Scripts\python db\migrate.py
   backend\.venv\Scripts\python db\seed_demo.py
   ```
3. Web: `cd web`, `npm install`, copy `.env.example` to `.env.local` and fill it.
4. Mobile: Flutter 3.50+, Android Studio, an emulator (see `mobile/README.md`).

## Run

1. Backend (port 8000):
   ```
   cd backend
   .venv\Scripts\python -m uvicorn app.main:app --host 0.0.0.0 --port 8000
   ```
   Check http://localhost:8000/health and http://localhost:8000/docs.
2. Web (port 3000):
   ```
   cd web
   npm run dev
   ```
   Open http://localhost:3000.
3. Mobile: open `mobile/` in Android Studio, start the emulator, press Run. The emulator reaches the backend at
   `http://10.0.2.2:8000`. Set the emulator location to Haveri (Extended controls - Location) so new cases appear
   on the map in the right place.

## Demo accounts

Created by `db/seed_demo.py`; the password of every account is `SEED_PASSWORD` in `backend/.env`.
Sample data is set in Haveri district, Karnataka (Haveri, Devagiri, Byadgi, Motebennur, Ranebennur, Hangal):
16 animals, 17 cases over 30 days, a lumpy skin disease cluster near Haveri, a foot-and-mouth cluster near Byadgi
and two active alerts. Running the seed again resets the demo.

| Email | Role | Use in |
|---|---|---|
| farmer1@pashusetu.test ... farmer6@pashusetu.test | Farmer | Mobile app |
| vet@pashusetu.test, vet2@pashusetu.test | Veterinarian | Web, http://localhost:3000/vet |
| lab@pashusetu.test | Laboratory | Web, http://localhost:3000/lab |
| officer@pashusetu.test | Animal husbandry officer | Web, http://localhost:3000/officer |

New sign-ups from the app are always farmers. Professional accounts are created by the administrator.

## Demo flow

1. Farmer (app): Check my animal -> photos -> symptoms / voice note -> result -> Ask a vet.
2. Vet (web, Case queue): open the case, add a review with treatment, request a lab test.
3. Lab (web, Lab requests): sample collected -> received -> testing -> positive result.
4. Officer (web, Surveillance): confirmed case and cluster on the map -> Alert farmers in this area.
5. Farmer (app, Alerts tab): the alert appears; the case shows vet notes and the lab result.

## Screening

Each check combines:

- symptoms ticked in the app, weighted per disease, with red flags and duration
- photos: OpenCV quality check, then an image model (healthy / FMD / LSD)
- the voice note: speech-to-text in English, Kannada or Hindi, symptoms picked from the transcript
- the animal's health history: recent vaccinations, earlier serious checks
- high-risk or confirmed cases within 5 km in the last 14 days

The result is a risk level (low / moderate / high / urgent), up to three likely conditions and a confidence value.
Screening results are preliminary and never a diagnosis; every result says so.

Image model: MobileNetV3-Large fine-tuned on the FMD-LSD differential diagnosis dataset (Mendeley Data,
doi:10.17632/ggpwpscjvm.1, CC BY 4.0). Test accuracy 97.6 %, macro F1 0.969 on 254 held-out photos.
Details in `ml/README.md` and `ml/results/`.

## Tests

```
cd backend && .venv\Scripts\python -m pytest -q      # 21 tests including a full farmer-vet-lab-officer flow
cd mobile && flutter analyze && flutter test
cd web && npm run lint && npm run build
```
