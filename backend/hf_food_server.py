"""Local Open-Source Hugging Face Food-101 Inference Server.

Downloads and serves `nateraw/food` (ViT-Base-Patch16-224 fine-tuned on Food-101,
Apache-2.0 license) from Hugging Face Hub for offline/local food recognition.
"""

from __future__ import annotations

import io
from contextlib import asynccontextmanager

from fastapi import FastAPI, File, UploadFile
from fastapi.middleware.cors import CORSMiddleware
from PIL import Image
from transformers import pipeline

MODEL_ID = "nateraw/food"
_classifier = None


@asynccontextmanager
async def lifespan(_: FastAPI):
    global _classifier
    _classifier = pipeline("image-classification", model=MODEL_ID)
    yield
    _classifier = None


app = FastAPI(
    title="kcal Hugging Face Food-101 Server",
    version="1.0.0",
    lifespan=lifespan,
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_methods=["*"],
    allow_headers=["*"],
)


@app.get("/health")
def health() -> dict[str, str]:
    return {"status": "ok", "model": MODEL_ID}


@app.post("/predict")
async def predict(file: UploadFile = File(...)) -> list[dict[str, object]]:
    if _classifier is None:
        raise RuntimeError("Model pipeline is not loaded yet.")
    raw = await file.read()
    image = Image.open(io.BytesIO(raw)).convert("RGB")
    results = _classifier(image, top_k=5)
    return [
        {"label": str(item["label"]), "score": float(item["score"])}
        for item in results
    ]
