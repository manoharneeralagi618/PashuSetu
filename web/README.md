# PashuSetu web dashboard

Next.js dashboard for veterinarians, laboratories and animal husbandry officers. Farmers use the mobile app.

| Page | Roles | What it does |
|---|---|---|
| `/` | all | Sign in (Supabase email + password), redirect by role |
| `/vet` | veterinarian | Case queue sorted by risk: awaiting review, lab pending, my cases, all |
| `/cases/[id]` | vet, lab, officer | Screening result, symptoms, photos, voice note, map; vets add reviews with treatments and request lab tests |
| `/lab` | lab (vet, officer read-only) | Request queue, sample ID and status, enter result |
| `/officer` | officer, vet | Map of cases, outbreak clusters, alerts, charts |
| `/alerts` | officer (vet read-only) | Issue an alert by clicking the map, withdraw or reactivate |

## Setup

```
npm install
copy .env.example .env.local
```

Fill `.env.local`:

```
NEXT_PUBLIC_SUPABASE_URL=https://<project>.supabase.co
NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY=sb_publishable_...
NEXT_PUBLIC_API_URL=http://localhost:8000
```

Only the publishable key goes here. The secret key stays in `backend/.env`.

## Run

```
npm run dev       # http://localhost:3000
npm run build     # production build
npm run lint
```

The backend must be running and allow the web origin (`CORS_ORIGINS` in `backend/.env`, default `http://localhost:3000`).

## Notes

- All data goes through the FastAPI backend with the user's access token; the browser never reads tables directly.
- Map tiles come from OpenStreetMap.
- `agentRules: false` in `next.config.ts` keeps `next dev` from generating extra instruction files.
