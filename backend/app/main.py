from dotenv import load_dotenv
load_dotenv()

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from app.api import emotions, art, health

app = FastAPI(
    title="EmotionForge AI",
    description="Turns emotions (from voice/text) into custom therapeutic art & animations",
    version="1.0.0",
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

app.include_router(health.router, prefix="/api/v1", tags=["health"])
app.include_router(emotions.router, prefix="/api/v1", tags=["emotions"])
app.include_router(art.router, prefix="/api/v1", tags=["art"])
