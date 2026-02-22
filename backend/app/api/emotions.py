from fastapi import APIRouter, UploadFile, File, HTTPException
from pydantic import BaseModel
from app.services.emotion_service import detect_emotion_from_text, transcribe_audio
from app.models.emotion import EmotionResult

router = APIRouter()


class TextEmotionRequest(BaseModel):
    text: str


@router.post("/emotions/analyze/text", response_model=EmotionResult)
async def analyze_text_emotion(request: TextEmotionRequest):
    """Detect emotion from a text input."""
    if not request.text.strip():
        raise HTTPException(status_code=400, detail="Text cannot be empty")
    return detect_emotion_from_text(request.text)


@router.post("/emotions/analyze/voice", response_model=EmotionResult)
async def analyze_voice_emotion(file: UploadFile = File(...)):
    """Transcribe voice audio and detect emotion. Accepts WAV/MP3/M4A."""
    allowed_types = {"audio/wav", "audio/mpeg", "audio/mp4", "audio/x-m4a", "audio/webm"}
    if file.content_type not in allowed_types:
        raise HTTPException(
            status_code=400,
            detail=f"Unsupported audio type: {file.content_type}. Use WAV, MP3, or M4A.",
        )
    audio_bytes = await file.read()
    if len(audio_bytes) > 25 * 1024 * 1024:  # 25MB limit
        raise HTTPException(status_code=400, detail="Audio file too large (max 25MB)")

    transcribed_text = transcribe_audio(audio_bytes)
    if not transcribed_text:
        raise HTTPException(status_code=422, detail="Could not transcribe audio")

    result = detect_emotion_from_text(transcribed_text)
    return result