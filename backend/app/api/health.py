from fastapi import APIRouter
import os

router = APIRouter()


@router.get("/health")
async def health_check():
    return {
        "status": "ok",
        "replicate_configured": bool(os.getenv("REPLICATE_API_TOKEN")),
        "version": "1.0.0",
    }