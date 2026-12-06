"""Train the image screening model (healthy / FMD / LSD) and export it for the backend.

Transfer learning from MobileNetV3-Large (ImageNet weights): small enough to run on CPU in the API.
Best epoch is chosen on validation macro F1; final numbers are reported on the held-out test split.

Outputs:
  ml/runs/<timestamp>/  metrics.json, confusion_matrix.png, history.csv, model.pt
  backend/app/models/image_v1.onnx and image_v1.json (labels, input size, normalisation, metrics)

Usage: python prepare.py && python train.py [--epochs 20]
"""

import argparse
import csv
import json
import time
from pathlib import Path

import numpy as np
import torch
from PIL import Image
from sklearn.metrics import accuracy_score, classification_report, confusion_matrix, f1_score
from torch import nn
from torch.utils.data import DataLoader, Dataset
from torchvision import models, transforms

ROOT = Path(__file__).resolve().parent
BACKEND_MODELS = ROOT.parent / "backend" / "app" / "models"
LABELS = ["healthy", "fmd", "lsd"]
SIZE = 224
MEAN = [0.485, 0.456, 0.406]
STD = [0.229, 0.224, 0.225]


class ImageSet(Dataset):
    def __init__(self, rows: list[dict], tf):
        self.rows, self.tf = rows, tf

    def __len__(self):
        return len(self.rows)

    def __getitem__(self, i):
        r = self.rows[i]
        img = Image.open(ROOT / r["path"]).convert("RGB")
        return self.tf(img), LABELS.index(r["label"])


def load_split() -> dict[str, list[dict]]:
    with (ROOT / "data" / "split.csv").open(encoding="utf8") as f:
        rows = list(csv.DictReader(f))
    return {s: [r for r in rows if r["split"] == s] for s in ("train", "val", "test")}


def build_model() -> nn.Module:
    m = models.mobilenet_v3_large(weights=models.MobileNet_V3_Large_Weights.IMAGENET1K_V2)
    m.classifier[3] = nn.Linear(m.classifier[3].in_features, len(LABELS))
    return m


@torch.no_grad()
def predict(model, loader, device):
    model.eval()
    ys, ps = [], []
    for x, y in loader:
        p = torch.softmax(model(x.to(device)), dim=1).cpu().numpy()
        ys.extend(y.numpy())
        ps.append(p)
    return np.array(ys), np.concatenate(ps)


def save_confusion(cm: np.ndarray, path: Path) -> None:
    import matplotlib
    matplotlib.use("Agg")
    import matplotlib.pyplot as plt

    fig, ax = plt.subplots(figsize=(4.6, 4))
    ax.imshow(cm, cmap="Greens")
    ax.set_xticks(range(len(LABELS)), [l.upper() for l in LABELS])
    ax.set_yticks(range(len(LABELS)), [l.upper() for l in LABELS])
    ax.set_xlabel("Predicted")
    ax.set_ylabel("Actual")
    for i in range(len(LABELS)):
        for j in range(len(LABELS)):
            ax.text(j, i, int(cm[i, j]), ha="center", va="center",
                    color="white" if cm[i, j] > cm.max() / 2 else "#121c2a", fontsize=12)
    ax.set_title("Test set confusion matrix")
    fig.tight_layout()
    fig.savefig(path, dpi=150)
    plt.close(fig)


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--epochs", type=int, default=20)
    ap.add_argument("--batch", type=int, default=32)
    ap.add_argument("--lr", type=float, default=3e-4)
    args = ap.parse_args()

    torch.manual_seed(42)
    device = "cuda" if torch.cuda.is_available() else "cpu"
    split = load_split()
    print(f"device {device}; train {len(split['train'])}, val {len(split['val'])}, test {len(split['test'])}")

    train_tf = transforms.Compose([
        transforms.RandomResizedCrop(SIZE, scale=(0.6, 1.0)),
        transforms.RandomHorizontalFlip(),
        transforms.RandomRotation(15),
        transforms.ColorJitter(0.3, 0.3, 0.2, 0.03),
        transforms.ToTensor(),
        transforms.Normalize(MEAN, STD),
    ])
    eval_tf = transforms.Compose([
        transforms.Resize(SIZE),
        transforms.CenterCrop(SIZE),
        transforms.ToTensor(),
        transforms.Normalize(MEAN, STD),
    ])
    loaders = {
        "train": DataLoader(ImageSet(split["train"], train_tf), batch_size=args.batch, shuffle=True, num_workers=4,
                            persistent_workers=True),
        "val": DataLoader(ImageSet(split["val"], eval_tf), batch_size=64, num_workers=2),
        "test": DataLoader(ImageSet(split["test"], eval_tf), batch_size=64, num_workers=2),
    }

    counts = np.bincount([LABELS.index(r["label"]) for r in split["train"]], minlength=len(LABELS))
    weights = torch.tensor(counts.sum() / (len(LABELS) * counts), dtype=torch.float32, device=device)
    model = build_model().to(device)
    loss_fn = nn.CrossEntropyLoss(weight=weights, label_smoothing=0.05)
    opt = torch.optim.AdamW(model.parameters(), lr=args.lr, weight_decay=1e-4)
    sched = torch.optim.lr_scheduler.CosineAnnealingLR(opt, T_max=args.epochs)

    run = ROOT / "runs" / time.strftime("%Y%m%d-%H%M%S")
    run.mkdir(parents=True)
    history, best_f1, best_state = [], -1.0, None
    for epoch in range(1, args.epochs + 1):
        model.train()
        total, n = 0.0, 0
        for x, y in loaders["train"]:
            x, y = x.to(device), y.to(device)
            opt.zero_grad()
            loss = loss_fn(model(x), y)
            loss.backward()
            opt.step()
            total += loss.item() * len(y)
            n += len(y)
        sched.step()
        yv, pv = predict(model, loaders["val"], device)
        f1 = f1_score(yv, pv.argmax(1), average="macro")
        acc = accuracy_score(yv, pv.argmax(1))
        history.append({"epoch": epoch, "train_loss": round(total / n, 4), "val_acc": round(acc, 4), "val_macro_f1": round(f1, 4)})
        print(f"epoch {epoch:2d}  loss {total / n:.4f}  val acc {acc:.3f}  val macro F1 {f1:.3f}")
        if f1 > best_f1:
            best_f1 = f1
            best_state = {k: v.detach().cpu().clone() for k, v in model.state_dict().items()}

    model.load_state_dict(best_state)
    yt, pt = predict(model, loaders["test"], device)
    pred = pt.argmax(1)
    report = classification_report(yt, pred, target_names=LABELS, output_dict=True, zero_division=0)
    cm = confusion_matrix(yt, pred, labels=list(range(len(LABELS))))
    metrics = {
        "dataset": "FMD-LSD differential diagnosis dataset, Mendeley Data, doi:10.17632/ggpwpscjvm.1 (CC BY 4.0)",
        "architecture": "MobileNetV3-Large, ImageNet pretrained, fine-tuned",
        "labels": LABELS,
        "split_sizes": {k: len(v) for k, v in split.items()},
        "best_val_macro_f1": round(best_f1, 4),
        "test_accuracy": round(accuracy_score(yt, pred), 4),
        "test_macro_f1": round(f1_score(yt, pred, average="macro"), 4),
        "per_class": {l: {k: round(report[l][k], 4) for k in ("precision", "recall", "f1-score", "support")} for l in LABELS},
        "confusion_matrix": cm.tolist(),
    }
    (run / "metrics.json").write_text(json.dumps(metrics, indent=2))
    with (run / "history.csv").open("w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=history[0].keys())
        w.writeheader()
        w.writerows(history)
    save_confusion(cm, run / "confusion_matrix.png")
    torch.save(best_state, run / "model.pt")
    print(json.dumps({k: metrics[k] for k in ("test_accuracy", "test_macro_f1", "per_class")}, indent=2))

    # Export for the backend (CPU inference with onnxruntime).
    BACKEND_MODELS.mkdir(parents=True, exist_ok=True)
    model.eval().cpu()
    dummy = torch.randn(1, 3, SIZE, SIZE)
    onnx_path = BACKEND_MODELS / "image_v1.onnx"
    torch.onnx.export(model, dummy, str(onnx_path), input_names=["image"], output_names=["logits"],
                      dynamic_axes={"image": {0: "batch"}, "logits": {0: "batch"}}, opset_version=17, dynamo=False)
    meta = {"version": "image-v1", "labels": LABELS, "size": SIZE, "mean": MEAN, "std": STD,
            "test_accuracy": metrics["test_accuracy"], "test_macro_f1": metrics["test_macro_f1"], "run": run.name}
    (BACKEND_MODELS / "image_v1.json").write_text(json.dumps(meta, indent=2))
    print(f"saved {run} and {onnx_path}")


if __name__ == "__main__":
    main()
