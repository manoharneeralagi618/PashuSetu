"""Create demo accounts and sample data around Haveri district, Karnataka.

Safe to run more than once: existing users are reused and their sample data is replaced.
Risk levels and suspected diseases are computed with the real screening rules (backend/app/screening).

Usage (from the repository root, with the backend virtual environment):
    backend\\.venv\\Scripts\\python db/seed_demo.py
"""

import json
import os
import random
import sys
import urllib.error
import urllib.request
from datetime import date, timedelta
from pathlib import Path

import psycopg
from dotenv import load_dotenv

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "backend"))
load_dotenv(ROOT / "backend" / ".env")

from app import storage  # noqa: E402
from app.screening.engine import ScreeningInput, Vaccination, assess  # noqa: E402

SUPABASE_URL = os.environ["SUPABASE_URL"].rstrip("/")
SECRET_KEY = os.environ["SUPABASE_SECRET_KEY"]
DATABASE_URL = os.environ["DATABASE_URL"]
PASSWORD = os.environ.get("SEED_PASSWORD")

USERS = [
    # email, role, full name, phone, language, village, district, lon, lat
    ("farmer1@pashusetu.test", "farmer", "Suresh Kumar", "9845012301", "kn", "Haveri", "Haveri", 75.404, 14.794),
    ("farmer2@pashusetu.test", "farmer", "Lakshmamma", "9845012302", "kn", "Devagiri", "Haveri", 75.418, 14.823),
    ("farmer3@pashusetu.test", "farmer", "Ramesh Gowda", "9845012303", "kn", "Byadgi", "Haveri", 75.487, 14.673),
    ("farmer4@pashusetu.test", "farmer", "Shivamma", "9845012304", "kn", "Motebennur", "Haveri", 75.470, 14.700),
    ("farmer5@pashusetu.test", "farmer", "Manjunath H", "9845012305", "hi", "Ranebennur", "Haveri", 75.621, 14.623),
    ("farmer6@pashusetu.test", "farmer", "Kavya Hegde", "9845012306", "en", "Hangal", "Haveri", 75.124, 14.764),
    ("vet@pashusetu.test", "veterinarian", "Dr. Ananya Rao", "9845012310", "en", "Haveri", "Haveri", 75.399, 14.796),
    ("vet2@pashusetu.test", "veterinarian", "Dr. Kiran Kumar", "9845012311", "en", "Byadgi", "Haveri", 75.485, 14.675),
    ("lab@pashusetu.test", "lab", "Dr. Priya Sharma", "9845012320", "en", "Hebbal", "Bengaluru Urban", 77.592, 13.035),
    ("officer@pashusetu.test", "officer", "Dr. Meera Rao", "9845012330", "en", "Haveri", "Haveri", 75.401, 14.792),
]

# tag, name, species, breed, sex, age (years), FMD vaccine days ago, LSD vaccine days ago (None = not given)
ANIMALS = {
    "farmer1@pashusetu.test": [
        ("KA-HVR-1024", "Gauri", "cattle", "Gir", "female", 4, 150, 300),
        ("KA-HVR-2041", "Ganga", "cattle", "Gir", "female", 5, 150, 300),
        ("KA-HVR-3082", "Lakshmi", "cattle", "Jersey cross", "female", 3, 150, None),
        ("KA-HVR-4119", "Nandi", "buffalo", "Murrah", "male", 6, 150, None),
    ],
    "farmer2@pashusetu.test": [
        ("KA-HVR-5150", "Kaveri", "cattle", "HF cross", "female", 4, 200, None),
        ("KA-HVR-5151", "Tunga", "cattle", "Hallikar", "female", 7, 200, None),
        ("KA-HVR-5152", "Bhadra", "cattle", "HF cross", "female", 2, 200, None),
    ],
    "farmer3@pashusetu.test": [
        ("KA-BYD-0311", "Belli", "cattle", "Amrit Mahal", "female", 5, 420, 250),
        ("KA-BYD-0312", "Kempi", "cattle", "Hallikar", "female", 6, 420, 250),
        ("KA-BYD-0313", "Basava", "cattle", "Hallikar", "male", 4, 420, 250),
    ],
    "farmer4@pashusetu.test": [
        ("KA-BYD-0421", "Chinni", "cattle", "Jersey cross", "female", 3, 500, None),
        ("KA-BYD-0422", "Rani", "buffalo", "Surti", "female", 5, 500, None),
    ],
    "farmer5@pashusetu.test": [
        ("KA-RNR-0511", "Kamadhenu", "cattle", "HF cross", "female", 5, 100, 100),
        ("KA-RNR-0512", "Shyama", "buffalo", "Murrah", "female", 6, 100, 100),
    ],
    "farmer6@pashusetu.test": [
        ("KA-HGL-0611", "Nandini", "cattle", "Gir", "female", 4, 60, 60),
        ("KA-HGL-0612", "Mallige", "goat", "Bannur", "female", 2, None, None),
    ],
}

# farmer, animal tag, days ago, status, duration, symptoms, notes, voice transcript
CASES = [
    # Lumpy skin cluster around Haveri and Devagiri
    ("farmer2@pashusetu.test", "KA-HVR-5151", 12, "confirmed", "3-5 days", ["skin_nodules", "high_fever", "swollen_lymph", "lethargy"],
     "Round lumps all over the neck and back.", None),
    ("farmer2@pashusetu.test", "KA-HVR-5150", 6, "lab_pending", "1-2 days", ["skin_nodules", "swollen_lymph", "high_fever"],
     "Same signs as Tunga last week.", None),
    ("farmer1@pashusetu.test", "KA-HVR-3082", 3, "vet_review", "1-2 days", ["skin_nodules", "high_fever", "milk_drop"],
     None, "ಹಸುವಿಗೆ ಜ್ವರ ಇದೆ, ಚರ್ಮದ ಮೇಲೆ ಗಂಟುಗಳು ಬಂದಿವೆ, ಹಾಲು ಕಡಿಮೆ ಆಗಿದೆ."),
    ("farmer2@pashusetu.test", "KA-HVR-5152", 2, "screened", "today", ["skin_nodules", "nasal_discharge"], None, None),
    ("farmer1@pashusetu.test", "KA-HVR-1024", 1, "screened", "today", ["high_fever", "off_feed", "lethargy"], None, None),
    # Foot-and-mouth cluster around Byadgi and Motebennur (vaccination overdue)
    ("farmer3@pashusetu.test", "KA-BYD-0311", 9, "confirmed", "3-5 days", ["mouth_blisters", "salivation", "hoof_lesions", "lameness", "high_fever"],
     "Drooling and not able to walk properly.", None),
    ("farmer3@pashusetu.test", "KA-BYD-0312", 7, "lab_pending", "1-2 days", ["mouth_blisters", "salivation", "off_feed"], None, None),
    ("farmer4@pashusetu.test", "KA-BYD-0421", 5, "vet_review", "1-2 days", ["salivation", "hoof_lesions", "lameness", "milk_drop"],
     None, "Cow is limping and saliva is coming from the mouth, milk is less."),
    ("farmer3@pashusetu.test", "KA-BYD-0313", 4, "vet_review", "1-2 days", ["mouth_blisters", "lameness"], None, None),
    ("farmer4@pashusetu.test", "KA-BYD-0422", 2, "screened", "today", ["salivation", "off_feed"], None, None),
    # Ranebennur
    ("farmer5@pashusetu.test", "KA-RNR-0512", 1, "vet_review", "today", ["throat_swelling", "breathing", "high_fever"],
     "Neck is swollen and breathing with noise.", "भैंस के गले में सूजन है और सांस लेने में तकलीफ है, तेज़ बुखार है।"),
    ("farmer5@pashusetu.test", "KA-RNR-0511", 16, "closed", "1-2 days", ["udder_swelling", "abnormal_milk", "milk_drop"], None, None),
    # Hangal
    ("farmer6@pashusetu.test", "KA-HGL-0611", 8, "screened", "3-5 days", ["high_fever", "swollen_lymph", "off_feed"], None, None),
    ("farmer6@pashusetu.test", "KA-HGL-0612", 21, "closed", "today", ["bloating", "off_feed"], "Ate a lot of green fodder.", None),
    # Older closed checks
    ("farmer1@pashusetu.test", "KA-HVR-2041", 25, "closed", "1-2 days", ["diarrhoea"], None, None),
    ("farmer1@pashusetu.test", "KA-HVR-4119", 18, "closed", "today", ["lameness"], "Small cut on the leg.", None),
    ("farmer2@pashusetu.test", "KA-HVR-5150", 27, "closed", "1-2 days", ["off_feed", "lethargy"], None, None),
]

# Vet review text per confirmed / lab / closed case, keyed by animal tag and days ago
REVIEWS = {
    ("KA-HVR-5151", 12): ("Multiple firm nodules 1-4 cm on neck, back and legs; prescapular lymph nodes enlarged; temperature 104.6 F.",
                          "Lumpy skin disease (clinical)", "lsd", "Isolate, control flies and ticks, soft feed and water nearby, report other cases.",
                          [("Meloxicam", "0.5 mg/kg IM once daily", 5), ("Oxytetracycline LA", "20 mg/kg IM", 3), ("Fly repellent spray", "Twice daily on body", 14)]),
    ("KA-HVR-5150", 6): ("Early nodules on neck, fever 104 F, lymph nodes swollen. Herd-mate confirmed positive last week.",
                         "Suspected lumpy skin disease", "lsd", "Keep separate from Tunga and other cattle, fly control, wait for PCR.",
                         [("Meloxicam", "0.5 mg/kg IM once daily", 3)]),
    ("KA-BYD-0311", 9): ("Ruptured vesicles on tongue and dental pad, interdigital lesions on both fore feet, profuse salivation, temperature 105 F.",
                         "Foot-and-mouth disease (clinical)", "fmd", "Strict isolation, wash mouth and feet with potassium permanganate 1:1000, no movement or sale of animals.",
                         [("Potassium permanganate wash", "1:1000, mouth and feet twice daily", 7), ("Boro-glycerine", "Apply on mouth lesions", 7), ("Meloxicam", "0.5 mg/kg IM", 3)]),
    ("KA-BYD-0312", 7): ("Vesicles on tongue, drooling, off feed. Same shed as confirmed FMD case.",
                         "Suspected foot-and-mouth disease", "fmd", "Isolate in the same shed as Belli, mouth wash, soft feed.",
                         [("Boro-glycerine", "Apply on mouth lesions", 5)]),
    ("KA-RNR-0511", 16): ("Right hind quarter hard and warm, clots in milk, CMT strongly positive.",
                          "Clinical mastitis", "mastitis", "Strip the quarter often, keep the shed dry, discard milk during treatment.",
                          [("Intramammary ceftriaxone", "One tube per quarter, twice daily", 3)]),
    ("KA-HGL-0612", 21): ("Left flank distended, frothy bloat after lush legume fodder. Relieved with antifoaming agent.",
                          "Frothy bloat", "bloat", "Introduce green fodder slowly, mix with dry fodder.", [("Turpentine oil + liquid paraffin", "30 ml + 500 ml orally once", 1)]),
    ("KA-HVR-2041", 25): ("Mild diarrhoea, alert and eating. Dehydration minimal.", "Simple indigestion", None, "Clean water, rice gruel, keep watching.", []),
    ("KA-HVR-4119", 18): ("Superficial wound above the right fore hoof, no swelling of the claw.", "Minor wound", None, "Clean daily and keep the floor dry.",
                          [("Povidone iodine", "Apply on wound daily", 5)]),
    ("KA-HVR-5150", 27): ("Mild fever 102.8 F after change of feed, recovered next day.", "Feed change, no disease", None, "Normal feeding.", []),
}

LAB = {
    # animal tag, days ago -> (test, sample, suspected, status, result outcome, result disease, details)
    ("KA-HVR-5151", 12): ("RT-PCR", "Skin nodule biopsy", "lsd", "completed", "positive", "lsd", "Capripoxvirus DNA detected (Ct 21.4)."),
    ("KA-HVR-5150", 6): ("RT-PCR", "Skin scab", "lsd", "testing", None, None, None),
    ("KA-BYD-0311", 9): ("Antigen ELISA", "Vesicle fluid", "fmd", "completed", "positive", "fmd", "FMDV serotype O antigen detected."),
    ("KA-BYD-0312", 7): ("Antigen ELISA", "Vesicle epithelium", "fmd", "sample_collected", None, None, None),
}

ALERTS = [
    # severity, disease, title, message, lon, lat, radius m, days ago, expires in days
    ("warning", "lsd", "Lumpy skin disease cases near Haveri and Devagiri",
     "Lumpy skin disease confirmed in this area. Check cattle daily for skin lumps and fever, control flies and ticks, "
     "keep sick animals separate and ask the vet about vaccination.", 75.411, 14.808, 8000, 4, 21),
    ("critical", "fmd", "Foot-and-mouth disease outbreak around Byadgi",
     "Foot-and-mouth disease confirmed in Byadgi taluk. Do not move, buy or sell cattle for 21 days. Isolate animals with "
     "drooling or limping and call the veterinary hospital or 1962.", 75.478, 14.686, 10000, 2, 21),
]


def admin_request(method: str, path: str, body: dict | None = None) -> dict:
    req = urllib.request.Request(
        f"{SUPABASE_URL}/auth/v1{path}",
        method=method,
        data=json.dumps(body).encode() if body is not None else None,
        headers={
            "apikey": SECRET_KEY,
            "Authorization": f"Bearer {SECRET_KEY}",
            "Content-Type": "application/json",
        },
    )
    with urllib.request.urlopen(req, timeout=30) as resp:
        return json.loads(resp.read() or b"{}")


def find_user_id(email: str) -> str | None:
    page = 1
    while True:
        data = admin_request("GET", f"/admin/users?page={page}&per_page=200")
        users = data.get("users", [])
        for u in users:
            if u.get("email") == email:
                return u["id"]
        if len(users) < 200:
            return None
        page += 1


def ensure_user(email: str, full_name: str, language: str) -> str:
    try:
        user = admin_request("POST", "/admin/users", {
            "email": email,
            "password": PASSWORD,
            "email_confirm": True,
            "user_metadata": {"full_name": full_name, "language": language},
        })
        return user["id"]
    except urllib.error.HTTPError as exc:
        if exc.code in (400, 422):
            uid = find_user_id(email)
            if uid:
                admin_request("PUT", f"/admin/users/{uid}", {"password": PASSWORD})
                return uid
        raise


POINT = "extensions.st_setsrid(extensions.st_makepoint(%s, %s), 4326)::extensions.geography"


def main() -> int:
    if not PASSWORD:
        print("SEED_PASSWORD is not set in backend/.env")
        return 1
    rng = random.Random(7)
    today = date.today()

    ids: dict[str, str] = {}
    home: dict[str, tuple[float, float]] = {}
    for email, role, name, phone, lang, village, district, lon, lat in USERS:
        ids[email] = ensure_user(email, name, lang)
        home[email] = (lon, lat)
        print(f"user {email:28} {role}")

    with psycopg.connect(DATABASE_URL) as conn, conn.transaction():
        for email, role, name, phone, lang, village, district, lon, lat in USERS:
            conn.execute(
                f"""
                update profiles set role = %s, full_name = %s, phone = %s, language = %s,
                       village = %s, district = %s, state = 'Karnataka', location = {POINT}
                where id = %s
                """,
                (role, name, phone, lang, village, district, lon, lat, ids[email]),
            )

        farmer_ids = [ids[e] for e in ANIMALS]
        # Remove stored files of earlier cases of the demo farmers, then their animals (cases cascade).
        photos = [r[0] for r in conn.execute(
            "select p.storage_path from case_photos p join cases c on c.id = p.case_id where c.farmer_id = any(%s)",
            (farmer_ids,)).fetchall()]
        voices = [r[0] for r in conn.execute(
            "select voice_path from cases where farmer_id = any(%s) and voice_path is not null", (farmer_ids,)).fetchall()]
        animal_photos = [r[0] for r in conn.execute(
            "select photo_path from animals where owner_id = any(%s) and photo_path is not null", (farmer_ids,)).fetchall()]
        conn.execute("delete from animals where owner_id = any(%s)", (farmer_ids,))
        conn.execute("delete from alerts where created_by = %s", (ids["officer@pashusetu.test"],))

        red_flags = {r[0] for r in conn.execute("select code from symptoms where is_red_flag").fetchall()}

        animal_ids: dict[str, str] = {}
        vaccinations: dict[str, list[Vaccination]] = {}
        for email, animals in ANIMALS.items():
            for tag, name, sp, breed, sex, age, fmd_days, lsd_days in animals:
                animal_id = conn.execute(
                    """
                    insert into animals (owner_id, tag_number, name, species, breed, sex, birth_date)
                    values (%s, %s, %s, %s, %s, %s, %s) returning id
                    """,
                    (ids[email], tag, name, sp, breed, sex, today - timedelta(days=365 * age + rng.randint(0, 200))),
                ).fetchone()[0]
                animal_ids[tag] = animal_id
                vaccinations[tag] = []
                for vaccine, days, cycle in (("FMD", fmd_days, 180), ("Lumpy Skin (Goat Pox vaccine)", lsd_days, 365)):
                    if days is None:
                        continue
                    given = today - timedelta(days=days)
                    conn.execute(
                        "insert into vaccinations (animal_id, vaccine, given_on, next_due, given_by) values (%s, %s, %s, %s, %s)",
                        (animal_id, vaccine, given, given + timedelta(days=cycle), "Govt. Veterinary Hospital, Haveri"),
                    )
                    vaccinations[tag].append(Vaccination(vaccine, given))

        vet_by_area = {"Byadgi": ids["vet2@pashusetu.test"], "Motebennur": ids["vet2@pashusetu.test"], "Ranebennur": ids["vet2@pashusetu.test"]}
        village_of = {u[0]: u[5] for u in USERS}
        lab_id = ids["lab@pashusetu.test"]
        placed: list[tuple[float, float, int, str]] = []  # lon, lat, days ago, risk level

        # Oldest first so that "nearby cases" counts only earlier reports.
        for email, tag, days, status, duration, symptoms, notes, transcript in sorted(CASES, key=lambda c: -c[2]):
            lon = home[email][0] + rng.uniform(-0.006, 0.006)
            lat = home[email][1] + rng.uniform(-0.006, 0.006)
            nearby = sum(1 for (x, y, d, lvl) in placed
                         if d >= days and d - days <= 14 and lvl in ("high", "urgent")
                         and abs(x - lon) < 0.045 and abs(y - lat) < 0.045)
            result = assess(ScreeningInput(
                symptom_codes=set(symptoms), red_flag_codes=red_flags, duration=duration, nearby_cases=nearby,
                vaccinations=vaccinations[tag], today=today - timedelta(days=days),
            ))
            placed.append((lon, lat, days, result.risk_level))
            created = today - timedelta(days=days)
            vet_id = vet_by_area.get(village_of[email], ids["vet@pashusetu.test"]) if status != "screened" else None
            review = REVIEWS.get((tag, days))
            confirmed = review[2] if status == "confirmed" and review else None
            case_number = f"PS-{created:%y%m%d}-{rng.randrange(16**5):05X}"
            case_id = conn.execute(
                f"""
                insert into cases (case_number, animal_id, farmer_id, assigned_vet_id, status, symptom_duration, notes,
                                   voice_transcript, location, risk_level, risk_score, confirmed_disease, created_at)
                values (%s, %s, %s, %s, %s, %s, %s, %s, {POINT}, %s, %s, %s,
                        now() - make_interval(days => %s, hours => %s))
                returning id
                """,
                (case_number, animal_ids[tag], ids[email], vet_id, status, duration, notes, transcript, lon, lat,
                 result.risk_level, result.risk_score, confirmed, days, rng.randint(1, 9)),
            ).fetchone()[0]
            for code in symptoms:
                conn.execute("insert into case_symptoms (case_id, symptom_code) values (%s, %s)", (case_id, code))
            conn.execute(
                """
                insert into ai_results (case_id, model_version, risk_level, risk_score, confidence, suspected,
                                        image_findings, symptom_findings, advice, created_at)
                values (%s, %s, %s, %s, %s, %s, %s, %s, %s, now() - make_interval(days => %s))
                """,
                (case_id, result.model_version, result.risk_level, result.risk_score, result.confidence,
                 json.dumps(result.suspected), json.dumps(result.image_findings), json.dumps(result.symptom_findings),
                 result.advice, days),
            )

            if review and status in ("lab_pending", "confirmed", "closed"):
                observations, diagnosis, disease, advice, meds = review
                reviewer = vet_id or ids["vet@pashusetu.test"]
                conn.execute(
                    """
                    insert into vet_reviews (case_id, vet_id, observations, diagnosis, disease_code, advice, agrees_with_ai, created_at)
                    values (%s, %s, %s, %s, %s, %s, %s, now() - make_interval(days => %s))
                    """,
                    (case_id, reviewer, observations, diagnosis, disease, advice,
                     bool(disease and result.suspected and result.suspected[0]["disease"] == disease), max(days - 1, 0)),
                )
                start = created + timedelta(days=1)
                for medicine, dosage, n in meds:
                    conn.execute(
                        """
                        insert into treatments (animal_id, case_id, prescribed_by, medicine, dosage, start_date, end_date)
                        values (%s, %s, %s, %s, %s, %s, %s)
                        """,
                        (animal_ids[tag], case_id, reviewer, medicine, dosage, start, start + timedelta(days=n - 1)),
                    )

            lab = LAB.get((tag, days))
            if lab:
                test, sample, suspected, lab_status, outcome, result_disease, details = lab
                req_id = conn.execute(
                    """
                    insert into lab_requests (case_id, requested_by, lab_user_id, test_type, sample_type, suspected_disease,
                                              status, sample_id, created_at)
                    values (%s, %s, %s, %s, %s, %s, %s, %s, now() - make_interval(days => %s)) returning id
                    """,
                    (case_id, vet_id or ids["vet@pashusetu.test"], lab_id, test, sample, suspected, lab_status,
                     None if lab_status == "requested" else f"BNG-{created:%y}-{rng.randint(1000, 9999)}", max(days - 1, 0)),
                ).fetchone()[0]
                if outcome:
                    conn.execute(
                        """
                        insert into lab_results (request_id, disease_code, outcome, method, details, reported_by, reported_at)
                        values (%s, %s, %s, %s, %s, %s, now() - make_interval(days => %s))
                        """,
                        (req_id, result_disease, outcome, test, details, lab_id, max(days - 3, 0)),
                    )

        for severity, disease, title, message, lon, lat, radius, days, expires in ALERTS:
            conn.execute(
                f"""
                insert into alerts (created_by, disease_code, severity, title, message, center, radius_m, created_at, expires_at)
                values (%s, %s, %s, %s, %s, {POINT}, %s, now() - make_interval(days => %s),
                        now() + make_interval(days => %s))
                """,
                (ids["officer@pashusetu.test"], disease, severity, title, message, lon, lat, radius, days, expires - days),
            )

    for bucket, paths in (("case-photos", photos), ("voice-notes", voices), ("animal-photos", animal_photos)):
        if paths:
            storage.delete(bucket, paths)
    print(f"{sum(len(a) for a in ANIMALS.values())} animals, {len(CASES)} cases, {len(ALERTS)} alerts")
    return 0


if __name__ == "__main__":
    sys.exit(main())
