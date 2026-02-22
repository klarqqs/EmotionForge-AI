from fastapi import APIRouter, HTTPException, UploadFile, File, Form
from app.models.art import ArtGenerationRequest, ArtGenerationResult, ArtStyle
from app.models.emotion import EmotionResult
from app.services.emotion_service import detect_emotion_from_text, transcribe_audio
from app.services.art_service import generate_art
from typing import Optional

router = APIRouter()


@router.post("/art/generate", response_model=ArtGenerationResult)
async def generate_art_from_text(request: ArtGenerationRequest):
    """Generate therapeutic art from text. Emotion is auto-detected."""
    if not request.text:
        raise HTTPException(status_code=400, detail="Text is required")

    emotion = detect_emotion_from_text(request.text)
    result = await generate_art(
        emotion=emotion,
        style=request.style,
        user_context=request.user_context or "",
        width=request.width,
        height=request.height,
    )
    return result


@router.post("/art/generate/voice", response_model=ArtGenerationResult)
async def generate_art_from_voice(
    file: UploadFile = File(...),
    style: ArtStyle = Form(ArtStyle.PAINTING),
    user_context: Optional[str] = Form(None),
):
    """Generate therapeutic art from a voice recording."""
    audio_bytes = await file.read()
    transcribed_text = transcribe_audio(audio_bytes)

    if not transcribed_text:
        raise HTTPException(status_code=422, detail="Could not transcribe audio")

    emotion = detect_emotion_from_text(transcribed_text)
    result = await generate_art(
        emotion=emotion,
        style=style,
        user_context=user_context or "",
    )
    return result


@router.post("/art/generate/emotion", response_model=ArtGenerationResult)
async def generate_art_from_emotion(
    emotion: EmotionResult,
    style: ArtStyle = ArtStyle.PAINTING,
    user_context: Optional[str] = None,
):
    """Generate art from a pre-computed EmotionResult (advanced use)."""
    result = await generate_art(
        emotion=emotion,
        style=style,
        user_context=user_context or "",
    )
    return result
