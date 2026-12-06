"""Image screening: OpenCV quality checks and the ONNX classifier trained in ml/train.py.

The model sees one photo at a time and returns probabilities for healthy, FMD and LSD.
If the model file is missing the module still runs the quality checks and reports no predictions,
so the API keeps working on a fresh checkout before training.
"""

import json
import logging
from functools import lru_cache
from pathlib import Path

import cv2
import numpy as np

log = logging.getLogger(__name__)

MODEL_DIR = Path(__file__).resolve().parent.parent / "models"
MODEL_FILE = MODEL_DIR / "image_v1.onnx"
META_FILE = MODEL_DIR / "image_v1.json"

# Same thresholds as ml/quality.py
MIN_SIDE = 160
DARK_MEAN = 40
BRIGHT_MEAN = 225
BLUR_VAR = 40.0


def quality_issues(img: np.ndarray) -> list[str]:
    issues = []
    h, w = img.shape[:2]
    if min(h, w) < MIN_SIDE:
        issues.append("too_small")
    grey = cv2.cvtColor(img, cv2.COLOR_BGR2GRAY)
    scale = 512 / max(h, w)
    if scale < 1:
        grey = cv2.resize(grey, (int(w * scale), int(h * scale)), interpolation=cv2.INTER_AREA)
    mean = float(grey.mean())
    if mean < DARK_MEAN:
        issues.append("too_dark")
    elif mean > BRIGHT_MEAN:
        issues.append("too_bright")
    if cv2.Laplacian(grey, cv2.CV_64F).var() < BLUR_VAR:
        issues.append("blurry")
    return issues


class ImageModel:
    def __init__(self, model_path: Path, meta: dict):
        import onnxruntime as ort

        self.session = ort.InferenceSession(str(model_path), providers=["CPUExecutionProvider"])
        self.labels: list[str] = meta["labels"]
        self.size: int = meta["size"]
        self.mean = np.array(meta["mean"], dtype=np.float32)
        self.std = np.array(meta["std"], dtype=np.float32)
        self.version: str = meta["version"]

    def _prepare(self, img: np.ndarray) -> np.ndarray:
        # Match torchvision eval transform: resize short side, centre crop, normalise.
        rgb = cv2.cvtColor(img, cv2.COLOR_BGR2RGB)
        h, w = rgb.shape[:2]
        s = self.size / min(h, w)
        rgb = cv2.resize(rgb, (max(self.size, round(w * s)), max(self.size, round(h * s))), interpolation=cv2.INTER_AREA)
        h, w = rgb.shape[:2]
        top, left = (h - self.size) // 2, (w - self.size) // 2
        rgb = rgb[top: top + self.size, left: left + self.size]
        x = (rgb.astype(np.float32) / 255.0 - self.mean) / self.std
        return x.transpose(2, 0, 1)[None]

    def predict(self, img: np.ndarray) -> dict[str, float]:
        logits = self.session.run(None, {"image": self._prepare(img)})[0][0]
        e = np.exp(logits - logits.max())
        p = e / e.sum()
        return {label: round(float(v), 3) for label, v in zip(self.labels, p)}


@lru_cache(maxsize=1)
def get_model() -> ImageModel | None:
    if not MODEL_FILE.exists() or not META_FILE.exists():
        log.warning("Image model not found at %s; photos get quality checks only", MODEL_FILE)
        return None
    try:
        return ImageModel(MODEL_FILE, json.loads(META_FILE.read_text()))
    except Exception:  # noqa: BLE001
        log.exception("Could not load image model")
        return None


def model_version() -> str | None:
    m = get_model()
    return m.version if m else None


def analyse(data: bytes, body_area: str) -> dict:
    """Analyse one photo. Returns a finding dict stored in ai_results.image_findings."""
    img = cv2.imdecode(np.frombuffer(data, dtype=np.uint8), cv2.IMREAD_COLOR)
    if img is None:
        return {"body_area": body_area, "usable": False, "issues": ["unreadable"]}
    issues = quality_issues(img)
    finding: dict = {"body_area": body_area, "usable": not issues, "issues": issues}
    model = get_model()
    # Unusable photos are kept for the vet but not classified: a guess from a dark or blurry photo misleads.
    if model is not None and not issues:
        probs = model.predict(img)
        finding["probabilities"] = probs
        finding["top"] = max(probs, key=probs.get)
        finding["model"] = model.version
    return finding
