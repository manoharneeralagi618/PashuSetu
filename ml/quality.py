"""Photo quality checks with OpenCV. The same thresholds are used in backend/app/screening/vision.py."""

import cv2
import numpy as np

MIN_SIDE = 160          # pixels
DARK_MEAN = 40          # mean grey level below this is too dark
BRIGHT_MEAN = 225       # above this is washed out
BLUR_VAR = 40.0         # variance of the Laplacian (on a 512 px copy) below this is too blurry


def decode(data: bytes) -> np.ndarray | None:
    """Decode image bytes to a BGR array. Returns None if the bytes are not an image."""
    arr = np.frombuffer(data, dtype=np.uint8)
    img = cv2.imdecode(arr, cv2.IMREAD_COLOR)
    return img


def check(img: np.ndarray) -> list[str]:
    """Return a list of problems: too_small, too_dark, too_bright, blurry. Empty list means usable."""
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
