"""Symptom weights per disease for rule-based preliminary screening.

Weights are a first draft (1 = weak sign, 4 = characteristic sign) and must be reviewed by a veterinarian.
Symptom codes match the `symptoms` table.
"""

DISEASE_SIGNS: dict[str, dict[str, int]] = {
    "fmd": {
        "mouth_blisters": 4, "salivation": 3, "hoof_lesions": 4, "lameness": 2,
        "high_fever": 1, "milk_drop": 1, "off_feed": 1,
    },
    "lsd": {
        "skin_nodules": 4, "swollen_lymph": 2, "high_fever": 1, "nasal_discharge": 1,
        "milk_drop": 1, "leg_swelling": 1, "lethargy": 1,
    },
    "hs": {
        "throat_swelling": 4, "breathing": 3, "high_fever": 2, "salivation": 1, "sudden_death": 2,
    },
    "bq": {
        "leg_swelling": 4, "lameness": 2, "high_fever": 1, "sudden_death": 2, "off_feed": 1,
    },
    "anthrax": {
        "sudden_death": 4, "bleeding": 4, "high_fever": 1,
    },
    "theileriosis": {
        "high_fever": 2, "swollen_lymph": 3, "off_feed": 1, "lethargy": 1, "milk_drop": 1,
    },
    "mastitis": {
        "udder_swelling": 3, "abnormal_milk": 4, "milk_drop": 1, "high_fever": 1,
    },
    "bloat": {
        "bloating": 4, "breathing": 1, "off_feed": 1,
    },
    "brucellosis": {
        "abortion": 4, "high_fever": 1,
    },
}

# Symptoms that need a vet urgently on their own.
EMERGENCY_SIGNS = {"sudden_death", "bleeding", "breathing"}

ADVICE = {
    "low": "No serious warning signs found. Keep watching the animal and repeat the check if it gets worse.",
    "moderate": "Some warning signs found. Keep the animal separate from the herd and ask a veterinarian to review.",
    "high": "Serious warning signs found. Isolate the animal now, do not move or sell animals, and request a veterinarian review.",
    "urgent": "Emergency signs found. Isolate the animal and call a veterinarian or the 1962 animal helpline immediately.",
}

DISCLAIMER = (
    "This is a preliminary screening only, not a diagnosis. "
    "A veterinarian must examine the animal to confirm any disease."
)
