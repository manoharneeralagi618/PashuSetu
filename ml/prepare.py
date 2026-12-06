"""Build the train / validation / test split from the raw dataset.

Raw data: ml/data/raw/images/{FMD, LSD, HEALTHY FMD, HEALTHY LSD}
(FMD-LSD differential diagnosis dataset, Mendeley Data, DOI 10.17632/ggpwpscjvm.1, CC BY 4.0).

The two healthy folders are merged into one "healthy" class. Each image is checked with OpenCV;
unreadable images are dropped, and quality problems are recorded. Exact duplicate files are removed
so the same picture cannot appear in both training and test data.

Output: ml/data/split.csv with columns path, label, split, issues.
"""

import csv
import hashlib
import random
from collections import Counter
from pathlib import Path

import cv2

from quality import check

ROOT = Path(__file__).resolve().parent
RAW = ROOT / "data" / "raw" / "images"
OUT = ROOT / "data" / "split.csv"
FOLDERS = {"FMD": "fmd", "LSD": "lsd", "HEALTHY FMD": "healthy", "HEALTHY LSD": "healthy"}
SPLITS = (0.7, 0.15, 0.15)
SEED = 42


def main() -> None:
    rows, seen = [], set()
    dropped = Counter()
    for folder, label in FOLDERS.items():
        for path in sorted((RAW / folder).iterdir()):
            if path.suffix.lower() not in {".jpg", ".jpeg", ".png", ".webp"}:
                continue
            digest = hashlib.sha256(path.read_bytes()).hexdigest()
            if digest in seen:
                dropped["duplicate"] += 1
                continue
            seen.add(digest)
            img = cv2.imread(str(path), cv2.IMREAD_COLOR)
            if img is None:
                dropped["unreadable"] += 1
                continue
            rows.append({"path": str(path.relative_to(ROOT)).replace("\\", "/"), "label": label,
                         "issues": ";".join(check(img))})

    rng = random.Random(SEED)
    by_label: dict[str, list[dict]] = {}
    for r in rows:
        by_label.setdefault(r["label"], []).append(r)
    for items in by_label.values():
        rng.shuffle(items)
        n = len(items)
        n_train, n_val = int(n * SPLITS[0]), int(n * SPLITS[1])
        for i, r in enumerate(items):
            r["split"] = "train" if i < n_train else "val" if i < n_train + n_val else "test"

    OUT.parent.mkdir(parents=True, exist_ok=True)
    with OUT.open("w", newline="", encoding="utf8") as f:
        w = csv.DictWriter(f, fieldnames=["path", "label", "split", "issues"])
        w.writeheader()
        w.writerows(rows)

    counts = Counter((r["label"], r["split"]) for r in rows)
    print(f"{len(rows)} images kept, dropped: {dict(dropped)}")
    for label in sorted(by_label):
        print(f"  {label:8s} train {counts[(label, 'train')]:4d}  val {counts[(label, 'val')]:4d}  test {counts[(label, 'test')]:4d}")
    issues = Counter(i for r in rows for i in r["issues"].split(";") if i)
    print(f"quality flags (kept for training): {dict(issues)}")


if __name__ == "__main__":
    main()
