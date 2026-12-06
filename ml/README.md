# PashuSetu image screening model

Classifies one livestock photo as **healthy**, **FMD** (foot-and-mouth disease) or **LSD** (lumpy skin disease).
The backend runs it on every photo a farmer uploads and combines the result with symptoms, voice report,
health history and nearby cases (`backend/app/screening/engine.py`). The output is a preliminary screening only.

## Dataset

FMD–LSD differential diagnosis dataset for beef cattle under farm conditions, Mendeley Data,
DOI [10.17632/ggpwpscjvm.1](https://doi.org/10.17632/ggpwpscjvm.1), licence CC BY 4.0.
1,683 smartphone photos: FMD 247, LSD 476, healthy 960 (healthy controls of both groups merged).

Download the zip from the dataset page and extract it so that the folders are
`ml/data/raw/images/FMD`, `LSD`, `HEALTHY FMD`, `HEALTHY LSD`. `ml/data/` is not committed.

## Steps

```
cd ml
py -3.12 -m venv .venv
.venv\Scripts\pip install torch torchvision --index-url https://download.pytorch.org/whl/cu126
.venv\Scripts\pip install -r requirements.txt
.venv\Scripts\python prepare.py     # OpenCV checks, duplicate removal, 70/15/15 stratified split
.venv\Scripts\python train.py       # fine-tune, evaluate on test split, export ONNX to the backend
```

`prepare.py` writes `data/split.csv`. `train.py` writes `runs/<time>/` (metrics, confusion matrix, history,
weights) and `backend/app/models/image_v1.onnx` + `image_v1.json`. `results/` keeps the numbers of the model
currently used by the backend.

## Model

- MobileNetV3-Large pretrained on ImageNet, last layer replaced, whole network fine-tuned.
- Augmentation: random resized crop, flip, rotation, colour jitter. Class-weighted cross entropy.
- Best epoch chosen on validation macro F1; test split used once for the final numbers.
- Exported to ONNX and run with onnxruntime on CPU in the API (about 20 ms per photo).

## Photo quality

`quality.py` (same thresholds in `backend/app/screening/vision.py`) flags photos that are too small, too dark,
too bright or blurry (variance of the Laplacian). Flagged photos are stored for the vet but not used for the
image prediction, and the farmer is told to retake them.

## Limits

- Three classes only. Other diseases (HS, BQ, mastitis, ...) are screened from symptoms.
- Photos come from one region and mostly show muzzle (FMD) and skin (LSD); accuracy on other body areas
  and other breeds will be lower. Results must be reviewed by a veterinarian.
