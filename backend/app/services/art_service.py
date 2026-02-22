import replicate
import os
from app.models.art import ArtGenerationResult, ArtStyle
from app.models.emotion import EmotionResult
from app.services.emotion_service import build_art_prompt

REPLICATE_API_TOKEN = os.getenv("REPLICATE_API_TOKEN")

# Replicate model IDs
MODELS = {
    ArtStyle.PAINTING: "stability-ai/sdxl:39ed52f2a78e934b3ba6e2a89f5b1c712de7dfea535525255b1aa35c5565e08b",
    ArtStyle.WATERCOLOR: "stability-ai/sdxl:39ed52f2a78e934b3ba6e2a89f5b1c712de7dfea535525255b1aa35c5565e08b",
    ArtStyle.SKETCH: "stability-ai/sdxl:39ed52f2a78e934b3ba6e2a89f5b1c712de7dfea535525255b1aa35c5565e08b",
    ArtStyle.ABSTRACT: "stability-ai/sdxl:39ed52f2a78e934b3ba6e2a89f5b1c712de7dfea535525255b1aa35c5565e08b",
    ArtStyle.ANIMATION: "lucataco/animate-diff:beecf59c4aee8d81bf04f0381033dfa10dc16e845b4ae00d281e2fa377e48a9f",
}

STYLE_MODIFIERS = {
    ArtStyle.PAINTING: "oil painting, rich texture, impasto technique, gallery art",
    ArtStyle.WATERCOLOR: "delicate watercolor, soft washes, paper texture, translucent layers",
    ArtStyle.SKETCH: "pencil sketch, charcoal drawing, expressive lines, tonal shading",
    ArtStyle.ABSTRACT: "abstract expressionism, non-representational, color field, gestural",
    ArtStyle.ANIMATION: "smooth animation frames, fluid motion, cinematic",
}


async def generate_art(
    emotion: EmotionResult,
    style: ArtStyle = ArtStyle.PAINTING,
    user_context: str = "",
    width: int = 768,
    height: int = 768,
) -> ArtGenerationResult:
    if not REPLICATE_API_TOKEN:
        raise ValueError("REPLICATE_API_TOKEN not set in environment variables")

    prompt_data = build_art_prompt(emotion, user_context)
    style_mod = STYLE_MODIFIERS.get(style, "")
    final_prompt = f"{prompt_data['positive']}, {style_mod}"

    model_id = MODELS[style]
    client = replicate.Client(api_token=REPLICATE_API_TOKEN)

    if style == ArtStyle.ANIMATION:
        output = client.run(
            model_id,
            input={
                "prompt": final_prompt,
                "negative_prompt": prompt_data["negative"],
                "num_frames": 16,
                "num_inference_steps": 25,
                "guidance_scale": 7.5,
            },
        )
        output_url = output[0] if isinstance(output, list) else str(output)
        is_animation = True
    else:
        output = client.run(
            model_id,
            input={
                "prompt": final_prompt,
                "negative_prompt": prompt_data["negative"],
                "width": width,
                "height": height,
                "num_inference_steps": 30,
                "guidance_scale": 7.5,
                "num_outputs": 1,
            },
        )
        output_url = output[0] if isinstance(output, list) else str(output)
        is_animation = False

    return ArtGenerationResult(
        image_url=output_url,
        is_animation=is_animation,
        emotion=emotion.primary_emotion.value,
        style=style.value,
        prompt_used=final_prompt,
        intensity=emotion.confidence,
    )
