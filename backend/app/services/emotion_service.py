from transformers import pipeline
from app.models.emotion import EmotionResult, EmotionLabel
import whisper
import tempfile, os

# Lazy-loaded models
_text_classifier = None
_whisper_model = None

EMOTION_TO_PROMPT = {
    "joy": {
        "style": "vibrant impressionism, golden hour light, warm brush strokes",
        "mood": "euphoric, expansive, radiant",
        "elements": "open fields, sunbursts, dancing light, flowing movement",
        "colors": "amber, coral, gold, soft white",
        "negative": "dark, gloomy, shadows, cold",
    },
    "sadness": {
        "style": "watercolor, muted palette, soft edges, washed tones",
        "mood": "melancholic, introspective, quiet",
        "elements": "rain, still water, empty benches, fog, bare trees",
        "colors": "slate blue, grey, muted teal, soft lavender",
        "negative": "bright, vibrant, cheerful, sharp",
    },
    "anger": {
        "style": "expressionist, high contrast, bold impasto strokes",
        "mood": "intense, turbulent, raw",
        "elements": "storm clouds, sharp geometry, fractured light, fire embers",
        "colors": "deep crimson, burnt orange, charcoal, jagged black",
        "negative": "soft, pastel, calm, gentle",
    },
    "fear": {
        "style": "chiaroscuro, dramatic shadows, surrealist",
        "mood": "tense, uncertain, ethereal",
        "elements": "labyrinthine corridors, fog, distant lights, tall silhouettes",
        "colors": "deep navy, cold grey, pale silver, pitch black",
        "negative": "bright, warm, inviting, clear",
    },
    "disgust": {
        "style": "dark symbolism, desaturated, textured",
        "mood": "unsettling, visceral, raw",
        "elements": "withered flora, decay, peeling surfaces, murky depths",
        "colors": "sickly green, ochre, muddy brown, dull grey",
        "negative": "clean, bright, fresh, vibrant",
    },
    "surprise": {
        "style": "pop art, kaleidoscopic, geometric abstraction",
        "mood": "electric, disorienting, alive",
        "elements": "bursting shapes, fragmented mirrors, cosmic patterns",
        "colors": "electric blue, magenta, neon yellow, white flash",
        "negative": "muted, still, monotone, calm",
    },
    "neutral": {
        "style": "minimalist, clean geometry, zen",
        "mood": "balanced, contemplative, serene",
        "elements": "still water, smooth stones, open sky, single horizon line",
        "colors": "warm white, soft grey, pale sand, sky blue",
        "negative": "chaotic, dark, intense, cluttered",
    },
    "love": {
        "style": "soft romanticism, luminous, tender brushwork",
        "mood": "warm, intimate, glowing",
        "elements": "intertwined forms, soft bokeh, petal falls, warm light",
        "colors": "rose gold, blush, warm ivory, deep burgundy",
        "negative": "cold, harsh, isolated, dark",
    },
}


def get_text_classifier():
    global _text_classifier
    if _text_classifier is None:
        _text_classifier = pipeline(
            "text-classification",
            model="j-hartmann/emotion-english-distilroberta-base",
            top_k=None,
        )
    return _text_classifier


def get_whisper_model():
    global _whisper_model
    if _whisper_model is None:
        _whisper_model = whisper.load_model("base")
    return _whisper_model


def detect_emotion_from_text(text: str) -> EmotionResult:
    classifier = get_text_classifier()
    results = classifier(text)[0]
    results_sorted = sorted(results, key=lambda x: x["score"], reverse=True)

    top = results_sorted[0]
    label = top["label"].lower()

    # Map model labels to our EmotionLabel enum
    label_map = {
        "joy": EmotionLabel.JOY,
        "sadness": EmotionLabel.SADNESS,
        "anger": EmotionLabel.ANGER,
        "fear": EmotionLabel.FEAR,
        "disgust": EmotionLabel.DISGUST,
        "surprise": EmotionLabel.SURPRISE,
        "neutral": EmotionLabel.NEUTRAL,
    }
    emotion = label_map.get(label, EmotionLabel.NEUTRAL)

    return EmotionResult(
        primary_emotion=emotion,
        confidence=round(top["score"], 4),
        all_scores={r["label"].lower(): round(r["score"], 4) for r in results_sorted},
        input_text=text,
    )


def transcribe_audio(audio_bytes: bytes) -> str:
    model = get_whisper_model()
    with tempfile.NamedTemporaryFile(suffix=".wav", delete=False) as f:
        f.write(audio_bytes)
        tmp_path = f.name
    try:
        result = model.transcribe(tmp_path)
        return result["text"].strip()
    finally:
        os.unlink(tmp_path)


def build_art_prompt(emotion: EmotionResult, user_context: str = "") -> dict:
    mapping = EMOTION_TO_PROMPT.get(emotion.primary_emotion.value, EMOTION_TO_PROMPT["neutral"])
    intensity = emotion.confidence

    # Scale complexity with intensity
    detail_level = "highly detailed" if intensity > 0.75 else "painterly" if intensity > 0.4 else "sketch-like"

    positive_prompt = (
        f"{detail_level} {mapping['style']}, "
        f"{mapping['mood']} atmosphere, "
        f"{mapping['elements']}, "
        f"color palette of {mapping['colors']}, "
        f"therapeutic art, emotional expression, fine art, masterpiece"
    )

    if user_context:
        positive_prompt = f"{user_context}, {positive_prompt}"

    return {
        "positive": positive_prompt,
        "negative": f"{mapping['negative']}, ugly, blurry, low quality, watermark, text, signature",
        "emotion": emotion.primary_emotion.value,
        "intensity": intensity,
    }
