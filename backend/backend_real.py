from pathlib import Path
from io import BytesIO

import torch
from fastapi import FastAPI, File, UploadFile
from fastapi.middleware.cors import CORSMiddleware
from PIL import Image
from torchvision import models, transforms

BASE_DIR = Path(__file__).resolve().parent
DATA_DIR = BASE_DIR / "plantvillage_250"
MODEL_PATH = BASE_DIR / "model.pth"

CLASS_NAMES = sorted([p.name for p in DATA_DIR.iterdir() if p.is_dir()])
NUM_CLASSES = len(CLASS_NAMES)

device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
model = models.mobilenet_v2(weights=None)
model.classifier[1] = torch.nn.Linear(model.classifier[1].in_features, NUM_CLASSES)
state = torch.load(MODEL_PATH, map_location=device)
model.load_state_dict(state)
model.to(device)
model.eval()

transform = transforms.Compose(
    [
        transforms.Resize((224, 224)),
        transforms.ToTensor(),
        transforms.Normalize(mean=[0.485, 0.456, 0.406], std=[0.229, 0.224, 0.225]),
    ]
)

app = FastAPI(title="Bitki Hastalik Backend")
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_methods=["*"],
    allow_headers=["*"],
)


@app.get("/health")
def health():
    return {"status": "ok", "classes": NUM_CLASSES}


@app.post("/predict")
async def predict(file: UploadFile = File(...)):
    content = await file.read()
    img = Image.open(BytesIO(content)).convert("RGB")
    x = transform(img).unsqueeze(0).to(device)

    with torch.no_grad():
        logits = model(x)
        probs = torch.softmax(logits, dim=1)[0]
        top_probs, top_idxs = torch.topk(probs, k=min(5, NUM_CLASSES))

    top5 = []
    for rank, (idx, prob) in enumerate(zip(top_idxs.tolist(), top_probs.tolist())):
        top5.append(
            {
                "class_id": idx,
                "class_name": CLASS_NAMES[idx],
                "confidence": float(prob),
            }
        )

    return {"top1": top5[0], "top5": top5}
