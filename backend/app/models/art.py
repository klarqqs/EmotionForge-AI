from pydantic import BaseModel
from enum import Enum
from typing import Optional


class ArtStyle(str, Enum):
    PAINTING = "painting"
    WATERCOLOR = "watercolor"
    SKETCH = "sketch"
    ABSTRACT = "abstract"
    ANIMATION = "animation"


class ArtGenerationResult(BaseModel):
    image_url: str
    is_animation: bool
    emotion: str
    style: str
    prompt_used: str
    intensity: float


class ArtGenerationRequest(BaseModel):
    text: Optional[str] = None
    style: ArtStyle = ArtStyle.PAINTING
    user_context: Optional[str] = None
    width: int = 768
    height: int = 768
