from app.screening.engine import ScreeningInput, assess, match_diseases

RED = {
    "high_fever", "salivation", "mouth_blisters", "lameness", "hoof_lesions", "skin_nodules",
    "throat_swelling", "breathing", "sudden_death", "bleeding",
}


def run(symptoms, duration=None, nearby=0):
    return assess(ScreeningInput(set(symptoms), RED, duration, nearby))


def test_no_symptoms_is_low_with_low_confidence():
    r = run([])
    assert r.risk_level == "low"
    assert r.suspected == []
    assert r.confidence <= 0.1


def test_fmd_signs_point_to_fmd():
    r = run(["mouth_blisters", "salivation", "hoof_lesions", "lameness"], "1-2 days")
    assert r.suspected[0]["disease"] == "fmd"
    assert r.risk_level in ("high", "urgent")


def test_skin_nodules_point_to_lsd():
    r = run(["skin_nodules", "swollen_lymph", "high_fever"])
    assert r.suspected[0]["disease"] == "lsd"


def test_emergency_sign_is_urgent():
    assert run(["sudden_death"]).risk_level == "urgent"


def test_mild_single_symptom_is_low():
    r = run(["diarrhoea"], "today")
    assert r.risk_level == "low"


def test_nearby_cases_raise_score():
    base = run(["skin_nodules"]).risk_score
    assert run(["skin_nodules"], nearby=4).risk_score > base


def test_confidence_capped_without_images():
    r = run(["skin_nodules", "swollen_lymph", "high_fever", "milk_drop", "lethargy", "nasal_discharge"])
    assert r.confidence <= 0.6


def test_weak_signs_alone_do_not_suggest_disease():
    assert match_diseases({"off_feed"}) == []


def test_result_always_has_disclaimer():
    assert "not a diagnosis" in run(["skin_nodules"]).disclaimer


# Photo, voice and history signals (rules-v2)

from datetime import date as _date

from app.screening.engine import Vaccination, vaccinated_against
from app.screening.speech import match_symptoms


def _photo(fmd=0.0, lsd=0.0, healthy=None, usable=True, area="skin"):
    healthy = round(1 - fmd - lsd, 3) if healthy is None else healthy
    return {"body_area": area, "usable": usable, "issues": [] if usable else ["blurry"],
            "probabilities": {"healthy": healthy, "fmd": fmd, "lsd": lsd}}


def test_photo_alone_suggests_lsd():
    out = assess(ScreeningInput(symptom_codes=set(), red_flag_codes=RED, image_findings=[_photo(lsd=0.9)]))
    assert out.suspected[0]["disease"] == "lsd"
    assert out.suspected[0]["sources"] == ["photos"]
    assert out.confidence > 0.1


def test_photo_strengthens_symptom_match():
    base = assess(ScreeningInput(symptom_codes={"skin_nodules"}, red_flag_codes=RED))
    fused = assess(ScreeningInput(symptom_codes={"skin_nodules"}, red_flag_codes=RED, image_findings=[_photo(lsd=0.95)]))
    assert fused.suspected[0]["disease"] == "lsd"
    assert fused.suspected[0]["match"] > base.suspected[0]["match"]
    assert fused.risk_score > base.risk_score
    assert "photos" in fused.suspected[0]["sources"]


def test_unusable_photo_is_ignored():
    out = assess(ScreeningInput(symptom_codes=set(), red_flag_codes=RED, image_findings=[_photo(lsd=0.95, usable=False)]))
    assert out.suspected == []
    assert out.confidence == 0.1


def test_healthy_photos_lower_score_without_red_flags():
    base = assess(ScreeningInput(symptom_codes={"off_feed", "lethargy"}, red_flag_codes=RED))
    out = assess(ScreeningInput(symptom_codes={"off_feed", "lethargy"}, red_flag_codes=RED, image_findings=[_photo(healthy=0.95)]))
    assert out.risk_score < base.risk_score


def test_photo_confidence_capped_below_one():
    out = assess(ScreeningInput(symptom_codes={"skin_nodules", "high_fever", "swollen_lymph", "milk_drop", "lethargy"},
                                red_flag_codes=RED, image_findings=[_photo(lsd=0.99), _photo(lsd=0.98)]))
    assert out.confidence <= 0.9


def test_recent_vaccination_lowers_match():
    today = _date(2026, 12, 1)
    plain = assess(ScreeningInput(symptom_codes={"mouth_blisters", "salivation"}, red_flag_codes=RED, today=today))
    vacc = assess(ScreeningInput(symptom_codes={"mouth_blisters", "salivation"}, red_flag_codes=RED, today=today,
                                 vaccinations=[Vaccination("FMD", _date(2026, 9, 1))]))
    assert vacc.suspected[0]["match"] < plain.suspected[0]["match"]
    assert {"history": "vaccinated", "disease": "fmd", "given_on": "2026-09-01"} in vacc.symptom_findings


def test_old_vaccination_ignored():
    covered = vaccinated_against([Vaccination("Lumpy Skin", _date(2024, 1, 1))], _date(2026, 12, 1))
    assert covered == {}


def test_recent_serious_case_raises_score():
    base = assess(ScreeningInput(symptom_codes={"off_feed"}, red_flag_codes=RED))
    out = assess(ScreeningInput(symptom_codes={"off_feed"}, red_flag_codes=RED, recent_animal_cases=1))
    assert out.risk_score == base.risk_score + 5
    assert {"history": "recent_cases", "count": 1} in out.symptom_findings


def test_voice_symptoms_count_and_are_marked():
    out = assess(ScreeningInput(symptom_codes=set(), red_flag_codes=RED, voice_codes={"skin_nodules", "high_fever"}))
    assert out.suspected[0]["disease"] == "lsd"
    assert {"symptom": "skin_nodules", "red_flag": True, "from_voice": True} in out.symptom_findings


def test_keyword_matching_three_languages():
    codes = {"high_fever", "skin_nodules", "off_feed", "milk_drop", "lameness"}
    assert match_symptoms("The cow has fever and lumps on the skin", codes) == {"high_fever", "skin_nodules"}
    assert match_symptoms("ಹಸುವಿಗೆ ಜ್ವರ ಇದೆ, ಮೇವು ತಿನ್ನುತ್ತಿಲ್ಲ", codes) == {"high_fever", "off_feed"}
    assert match_symptoms("गाय को बुखार है और दूध कम हो गया", codes) == {"high_fever", "milk_drop"}
    assert match_symptoms("", codes) == set()
