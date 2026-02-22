from pydantic import BaseModel
from enum import Enum
from typing import Optional, Dict


class EmotionLabel(str, Enum):
    JOY = "joy"
    SADNESS = "sadness"
    ANGER = "anger"
    FEAR = "fear"
    DISGUST = "disgust"
    SURPRISE = "surprise"
    NEUTRAL = "neutral"
    LOVE = "love"


class EmotionResult(BaseModel):
    primary_emotion: EmotionLabel
    confidence: float
    all_scores: Dict[str, float]
    input_text: Optional[str] = None
