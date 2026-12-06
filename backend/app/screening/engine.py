"""Preliminary risk assessment.

Inputs:
- reported symptoms (ticked in the app or heard in the voice note) and how long they have lasted
- photo findings from the image model (healthy / FMD / LSD probabilities and photo quality)
- animal health history: recent vaccinations and earlier serious cases for the same animal
- suspected or confirmed cases reported nearby recently

Output is always preliminary: confidence stays below 0.9 and every result carries the disclaimer.
"""

from dataclasses import dataclass, field
from datetime import date

from .rules import ADVICE, DISEASE_SIGNS, DISCLAIMER, EMERGENCY_SIGNS

RULES_VERSION = "rules-v2"
MODEL_VERSION = RULES_VERSION  # kept for callers that read the plain rules version

DURATION_POINTS = {"today": 0, "1-2 days": 5, "3-5 days": 10, "more than 5 days": 15}

IMAGE_DISEASES = ("fmd", "lsd")
IMAGE_SIGNAL = 0.5          # photo probability needed before a disease counts as seen in the photos
VACCINE_FACTOR = 0.7        # match is reduced by 30 % if the animal was vaccinated for that disease
VACCINE_DAYS = 365

# Words in a vaccine name that tell which disease it protects against.
VACCINE_WORDS = {
    "fmd": ["fmd", "foot", "mouth", "khurpaka", "ಕಾಲುಬಾಯಿ"],
    "lsd": ["lsd", "lumpy", "goatpox", "goat pox", "ಚರ್ಮಗಂಟು"],
    "hs": ["hs", "haemorrhagic", "hemorrhagic", "septic", "galghotu", "ಗಳಲೆ"],
    "bq": ["bq", "black quarter", "blackleg"],
    "brucellosis": ["brucell", "s19", "rb51"],
    "anthrax": ["anthrax"],
    "theileriosis": ["theiler", "raksha"],
    "ppr": ["ppr"],
}


@dataclass
class Vaccination:
    vaccine: str
    given_on: date


@dataclass
class ScreeningInput:
    symptom_codes: set[str]
    red_flag_codes: set[str]
    duration: str | None = None
    nearby_cases: int = 0
    image_findings: list[dict] = field(default_factory=list)
    voice_codes: set[str] = field(default_factory=set)
    vaccinations: list[Vaccination] = field(default_factory=list)
    recent_animal_cases: int = 0
    image_model: str | None = None
    today: date | None = None


@dataclass
class ScreeningOutput:
    risk_level: str
    risk_score: float
    confidence: float
    suspected: list[dict]
    symptom_findings: list[dict]
    image_findings: list[dict]
    advice: str
    disclaimer: str
    model_version: str = MODEL_VERSION


def match_diseases(symptoms: set[str]) -> list[dict]:
    """Score each disease by the share of its weighted signs that are present."""
    results = []
    for disease, signs in DISEASE_SIGNS.items():
        present = {s: w for s, w in signs.items() if s in symptoms}
        if not present:
            continue
        # A disease is only suggested when at least one strong sign (weight >= 3) is present
        # or several weaker signs add up.
        strong = any(w >= 3 for w in present.values())
        matched = sum(present.values())
        if not strong and matched < 3:
            continue
        results.append({
            "disease": disease,
            "match": round(matched / sum(signs.values()), 2),
            "signs": sorted(present),
        })
    results.sort(key=lambda r: r["match"], reverse=True)
    return results[:3]


def vaccinated_against(vaccinations: list[Vaccination], today: date) -> dict[str, date]:
    """Diseases covered by a vaccination given within the last year, with the latest date."""
    covered: dict[str, date] = {}
    for v in vaccinations:
        if (today - v.given_on).days > VACCINE_DAYS or v.given_on > today:
            continue
        name = v.vaccine.lower()
        for disease, words in VACCINE_WORDS.items():
            if any(w in name for w in words) and (disease not in covered or v.given_on > covered[disease]):
                covered[disease] = v.given_on
    return covered


def image_evidence(findings: list[dict]) -> tuple[dict[str, float], float | None, int]:
    """Highest probability per disease over usable photos, mean healthy probability, usable photo count."""
    usable = [f for f in findings if f.get("usable") and f.get("probabilities")]
    best = {d: max((f["probabilities"].get(d, 0.0) for f in usable), default=0.0) for d in IMAGE_DISEASES}
    healthy = sum(f["probabilities"].get("healthy", 0.0) for f in usable) / len(usable) if usable else None
    return best, healthy, len(usable)


def assess(data: ScreeningInput) -> ScreeningOutput:
    today = data.today or date.today()
    symptoms = data.symptom_codes | data.voice_codes
    red_flags = symptoms & data.red_flag_codes
    suspected = match_diseases(symptoms)
    for s in suspected:
        s["sources"] = ["symptoms"]

    # Photos
    img_best, img_healthy, usable_photos = image_evidence(data.image_findings)
    by_code = {s["disease"]: s for s in suspected}
    for d in IMAGE_DISEASES:
        p = img_best[d]
        if p < IMAGE_SIGNAL:
            continue
        if d in by_code:
            s = by_code[d]
            s["match"] = round(0.5 * s["match"] + 0.5 * p, 2)
            s["sources"].append("photos")
            s["photo_probability"] = round(p, 2)
        else:
            entry = {"disease": d, "match": round(0.8 * p, 2), "signs": [], "sources": ["photos"],
                     "photo_probability": round(p, 2)}
            suspected.append(entry)
            by_code[d] = entry

    # Health history
    history: list[dict] = []
    covered = vaccinated_against(data.vaccinations, today)
    for d, given in covered.items():
        if d in by_code:
            by_code[d]["match"] = round(by_code[d]["match"] * VACCINE_FACTOR, 2)
            by_code[d]["vaccinated_on"] = given.isoformat()
        history.append({"history": "vaccinated", "disease": d, "given_on": given.isoformat()})
    if data.recent_animal_cases:
        history.append({"history": "recent_cases", "count": data.recent_animal_cases})

    suspected.sort(key=lambda r: r["match"], reverse=True)
    suspected = suspected[:3]
    top_match = suspected[0]["match"] if suspected else 0.0

    score = 0.0
    score += min(len(red_flags), 4) * 12          # up to 48
    score += min(len(symptoms - red_flags), 4) * 3  # up to 12
    score += top_match * 25                        # up to 25
    score += DURATION_POINTS.get((data.duration or "").lower(), 0)
    if data.nearby_cases:
        score += min(data.nearby_cases, 5) * 2      # up to 10
    photo_signal = max(img_best.values())
    if photo_signal >= IMAGE_SIGNAL:
        score += photo_signal * 20                 # up to 20
    elif img_healthy is not None and img_healthy >= 0.8 and not red_flags:
        score -= 5
    if data.recent_animal_cases:
        score += 5
    score = round(max(0.0, min(score, 100.0)), 1)

    if symptoms & EMERGENCY_SIGNS or score >= 75:
        level = "urgent"
    elif score >= 50:
        level = "high"
    elif score >= 25:
        level = "moderate"
    else:
        level = "low"

    # Confidence grows with the amount of evidence. Without usable photos it stays at or below 0.6.
    evidence = min(len(symptoms), 5) / 5
    confidence = 0.25 + 0.35 * evidence
    if usable_photos:
        confidence = min(confidence + 0.15 + 0.05 * min(usable_photos, 2), 0.9)
    if not symptoms and not usable_photos:
        confidence = 0.1

    symptom_findings: list[dict] = [
        {"symptom": s, "red_flag": s in red_flags, **({"from_voice": True} if s in data.voice_codes - data.symptom_codes else {})}
        for s in sorted(symptoms)
    ]
    if data.nearby_cases:
        symptom_findings.append({"nearby_cases": data.nearby_cases})
    symptom_findings.extend(history)

    version = RULES_VERSION + (f"+{data.image_model}" if data.image_model and data.image_findings else "")
    return ScreeningOutput(
        risk_level=level,
        risk_score=score,
        confidence=round(confidence, 2),
        suspected=suspected,
        symptom_findings=symptom_findings,
        image_findings=data.image_findings,
        advice=ADVICE[level],
        disclaimer=DISCLAIMER,
        model_version=version,
    )
