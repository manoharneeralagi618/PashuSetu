"""Voice reports: speech-to-text with faster-whisper, then keyword matching to symptom codes.

Farmers speak in Kannada, Hindi or English (often mixed). The transcript is stored with the case and
the matched symptoms are added to the screening. Matching is keyword based and deliberately simple:
it only adds symptoms whose key words appear in the transcript.
"""

import logging
import os
import re
import tempfile
from functools import lru_cache

from ..config import get_settings

log = logging.getLogger(__name__)

# Key words per symptom code. Lower case; Kannada and Hindi in native script plus common romanised forms.
# "a+b" means both parts must appear somewhere in the transcript.
KEYWORDS: dict[str, list[str]] = {
    "high_fever": ["fever", "temperature", "hot body", "ಜ್ವರ", "ಬಿಸಿ", "jwara", "बुखार", "ताप", "bukhar", "bukhaar"],
    "salivation": ["saliva", "drool", "foam", "frothing", "ಜೊಲ್ಲು", "ನೊರೆ", "jollu", "लार", "झाग", "laar"],
    "mouth_blisters": ["blister in mouth", "mouth blister", "mouth sore", "tongue", "ಬಾಯಿ ಹುಣ್ಣು", "ನಾಲಿಗೆ", "ಗುಳ್ಳೆ",
                       "मुंह में छाले", "छाले", "जीभ", "chhale"],
    "lameness": ["limp", "lame", "cannot walk", "not walking", "ಕುಂಟ", "kunt", "लंगड़", "langda", "langad"],
    "hoof_lesions": ["hoof", "hooves", "foot wound", "ಗೊರಸು", "gorasu", "खुर", "khur"],
    "skin_nodules": ["lump", "nodule", "bumps on skin", "swelling on skin", "ಗಂಟು", "gantu", "गांठ", "गाँठ", "ganth", "lumpy"],
    "throat_swelling": ["throat", "neck swelling", "swollen neck", "ಗಂಟಲು", "ಕುತ್ತಿಗೆ", "gantalu", "गला", "गले", "गर्दन", "gala"],
    "breathing": ["breath", "breathing", "panting", "gasping", "ಉಸಿರು", "usiru", "सांस", "साँस", "saans", "हांफ"],
    "sudden_death": ["died", "dead", "death", "ಸತ್ತ", "ಸಾವು", "satta", "मर गई", "मर गया", "मौत", "mar gayi"],
    "bleeding": ["bleed", "blood from", "ರಕ್ತ", "rakta", "खून", "khoon"],
    "off_feed": ["not eating", "stopped eating", "eat+not", "food+not", "no appetite", "off feed", "ತಿನ್ನುತ್ತಿಲ್ಲ", "ಮೇವು ತಿನ್ನ", "tinnuttilla",
                 "नहीं खा", "चारा नहीं", "khana nahi", "chara nahi"],
    "milk_drop": ["less milk", "milk reduced", "milk dropped", "milk is low", "ಹಾಲು ಕಡಿಮೆ", "halu kadime",
                  "दूध कम", "doodh kam", "milk+less", "milk+low", "milk+reduc", "milk+drop", "milk+decreas",
                  "ಹಾಲು+ಕಡಿಮೆ", "दूध+कम"],
    "bloating": ["bloat", "stomach swollen", "belly swollen", "ಹೊಟ್ಟೆ ಉಬ್ಬ", "hotte ubba", "पेट फूल", "अफारा", "pet phool"],
    "diarrhoea": ["diarrhoea", "diarrhea", "loose motion", "loose dung", "ಭೇದಿ", "bhedi", "दस्त", "dast", "पतला गोबर"],
    "udder_swelling": ["udder", "teat", "ಕೆಚ್ಚಲು", "kechalu", "थन", "than"],
    "abnormal_milk": ["blood in milk", "clots in milk", "milk clot", "ಹಾಲಿನಲ್ಲಿ ರಕ್ತ", "ಹಾಲಿನಲ್ಲಿ ಗಡ್ಡೆ", "दूध में खून", "दूध में थक्के"],
    "nasal_discharge": ["nose running", "runny nose", "nasal", "watery eyes", "ಮೂಗು", "ಕಣ್ಣಲ್ಲಿ ನೀರು", "moogu",
                        "नाक बह", "आंख से पानी", "naak"],
    "lethargy": ["weak", "dull", "lying down", "tired", "ಮಂಕು", "ನಿತ್ರಾಣ", "ಸುಸ್ತು", "sustu", "सुस्त", "कमजोर", "sust", "kamzor"],
    "swollen_lymph": ["lymph", "gland swelling", "ಗ್ರಂಥಿ", "ग्रंथि", "गिल्टी"],
    "leg_swelling": ["leg swelling", "swollen leg", "thigh swelling", "ಕಾಲು ಊತ", "ಕಾಲಿನಲ್ಲಿ ಊತ", "पैर में सूजन", "पैर सूज"],
    "abortion": ["abortion", "aborted", "miscarriage", "dead calf", "ಗರ್ಭಪಾತ", "garbhapata", "गर्भपात", "garbhpat"],
}

LANGS = {"en", "kn", "hi"}


@lru_cache(maxsize=1)
def _model():
    from faster_whisper import WhisperModel

    settings = get_settings()
    return WhisperModel(settings.whisper_model, device="cpu", compute_type="int8")


def transcribe(data: bytes, suffix: str, language: str | None) -> str | None:
    """Return the transcript, or None if speech-to-text is off or fails."""
    if not get_settings().whisper_model:
        return None
    path = None
    try:
        with tempfile.NamedTemporaryFile(suffix=f".{suffix}", delete=False) as f:
            f.write(data)
            path = f.name
        segments, _info = _model().transcribe(
            path,
            language=language if language in LANGS else None,
            beam_size=1,
            vad_filter=True,
            condition_on_previous_text=False,
        )
        text = " ".join(s.text.strip() for s in segments).strip()
        return text or None
    except Exception:  # noqa: BLE001
        log.exception("Voice transcription failed")
        return None
    finally:
        if path:
            try:
                os.remove(path)
            except OSError:
                pass


def match_symptoms(text: str | None, valid_codes: set[str]) -> set[str]:
    if not text:
        return set()
    t = re.sub(r"\s+", " ", text.lower())
    found = set()
    for code, words in KEYWORDS.items():
        if code in valid_codes and any(all(part in t for part in w.split("+")) for w in words):
            found.add(code)
    return found
