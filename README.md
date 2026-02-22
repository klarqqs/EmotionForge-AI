# 🔮 EmotionForge AI

> Turn your emotions into therapeutic art and animations — using AI.

EmotionForge AI detects emotions from voice or text and generates personalized artwork through Stable Diffusion. Built for mental health expression, journaling, and emotional exploration.

![EmotionForge Banner](https://via.placeholder.com/1200x400/0D0F14/7B68EE?text=EmotionForge+AI)

---

## ✨ Features

- 🎤 **Voice & text input** — speak or write how you feel
- 🧠 **Emotion detection** — powered by `distilroberta-base` (7 emotions + love)
- 🎨 **AI art generation** — Stable Diffusion XL via Replicate API
- 🎬 **Animations** — AnimateDiff for motion art
- 📖 **Emotion journal** — track your art over time (local, private)
- 💬 **Therapeutic reflection prompts** — guided introspection after each piece
- 🌍 **Cross-platform** — Flutter (iOS, Android, Web, Desktop)

---

## 🏗 Architecture

```
User Input (voice/text)
       │
       ▼
FastAPI Backend (Python)
  ├── Whisper  ────── Speech-to-text
  ├── DistilRoBERTa ─ Emotion detection
  └── Prompt Builder ─ Emotion → SD prompt
       │
       ▼
Replicate API (Stable Diffusion XL / AnimateDiff)
       │
       ▼
Flutter App (iOS / Android / Web)
  ├── Emotion Orb  ── Reactive visual feedback
  ├── Art Canvas  ── Display generated art
  └── Journal    ── Local Hive storage
```

---

## 🚀 Quick Start

### Prerequisites

- Python 3.10+
- Flutter 3.19+
- [Replicate](https://replicate.com) API token (free tier available)

### 1. Clone

```bash
git clone https://github.com/your-org/emotionforge-ai.git
cd emotionforge-ai
```

### 2. Backend Setup

```bash
cd backend
python -m venv venv
source venv/bin/activate  # Windows: venv\Scripts\activate
pip install -r requirements.txt

# Configure environment
cp .env.example .env
# Edit .env and add your REPLICATE_API_TOKEN

# Start the server
uvicorn app.main:app --reload --port 8000
```

API will be available at `http://localhost:8000`
Swagger docs at `http://localhost:8000/docs`

### 3. Flutter App Setup

```bash
cd flutter_app
flutter pub get

# Run (with your backend URL)
flutter run --dart-define=API_BASE_URL=http://localhost:8000/api/v1
```

---

## 🛠 Troubleshooting

### `ModuleNotFoundError: No module named 'pkg_resources'`
Your pip version is outdated. Fix with:
```bash
pip install --upgrade pip setuptools
pip install -r requirements.txt
```

### `openai-whisper` fails to install on Python 3.9 / Apple Silicon
The pinned version may not build on your environment. Use:
```bash
pip install openai-whisper
```
Or change `requirements.txt` to `openai-whisper>=20231105` and re-run install.

### `replicate_configured: false` on health check
Your `.env` token isn't loading. Add this to the top of `app/main.py`:
```python
from dotenv import load_dotenv
load_dotenv()
```
And make sure `python-dotenv` is installed: `pip install python-dotenv`

### Slow first run
The emotion model (`distilroberta-base`) and Whisper download on first use (~500MB total). Subsequent runs are instant.

---

## 📡 API Reference

### Detect Emotion from Text
```http
POST /api/v1/emotions/analyze/text
Content-Type: application/json

{
  "text": "I feel overwhelmed and tired but somehow hopeful"
}
```

**Response:**
```json
{
  "primary_emotion": "sadness",
  "confidence": 0.73,
  "all_scores": {
    "sadness": 0.73,
    "joy": 0.08,
    "neutral": 0.07,
    ...
  },
  "input_text": "I feel overwhelmed and tired..."
}
```

### Generate Art from Text
```http
POST /api/v1/art/generate
Content-Type: application/json

{
  "text": "I feel a quiet kind of grief today",
  "style": "watercolor",
  "width": 768,
  "height": 768
}
```

**Styles:** `painting` | `watercolor` | `sketch` | `abstract` | `animation`

**Response:**
```json
{
  "image_url": "https://replicate.delivery/...",
  "is_animation": false,
  "emotion": "sadness",
  "style": "watercolor",
  "prompt_used": "delicate watercolor, muted palette...",
  "intensity": 0.73
}
```

### Generate Art from Voice
```http
POST /api/v1/art/generate/voice
Content-Type: multipart/form-data

file: <audio/wav>
style: painting
```

---

## 🗂 Project Structure

```
emotionforge-ai/
├── backend/
│   ├── app/
│   │   ├── main.py              # FastAPI app
│   │   ├── api/
│   │   │   ├── emotions.py      # Emotion detection endpoints
│   │   │   ├── art.py           # Art generation endpoints
│   │   │   └── health.py        # Health check
│   │   ├── services/
│   │   │   ├── emotion_service.py  # Detection + prompt building
│   │   │   └── art_service.py      # Replicate integration
│   │   └── models/
│   │       ├── emotion.py       # Pydantic models
│   │       └── art.py           # Pydantic models
│   ├── requirements.txt
│   └── .env.example
│
└── flutter_app/
    ├── lib/
    │   ├── main.dart
    │   ├── theme/app_theme.dart    # Design system
    │   ├── screens/
    │   │   └── forge_screen.dart   # Main screen
    │   ├── widgets/
    │   │   ├── emotion_orb.dart    # Animated orb
    │   │   ├── input_panel.dart    # Text/voice input
    │   │   ├── style_selector.dart # Art style picker
    │   │   └── art_result_view.dart# Art display + journal
    │   ├── models/models.dart      # Data models
    │   └── services/api_service.dart # API client
    └── pubspec.yaml
```

---

## 🎨 Emotion → Art Mapping

| Emotion   | Style Keywords | Colors |
|-----------|----------------|--------|
| Joy       | Vibrant impressionism, golden hour | Amber, coral, gold |
| Sadness   | Watercolor, muted, soft edges | Slate blue, grey, teal |
| Anger     | Expressionist, high contrast | Crimson, burnt orange, charcoal |
| Fear      | Chiaroscuro, surrealist | Navy, cold grey, black |
| Disgust   | Dark symbolism, desaturated | Sickly green, ochre, brown |
| Surprise  | Pop art, kaleidoscopic | Electric blue, magenta, neon |
| Neutral   | Minimalist, zen | Warm white, sand, sky blue |
| Love      | Soft romanticism, luminous | Rose gold, blush, burgundy |

---

## 🤝 Contributing

Contributions are very welcome! This project is built to grow with the community.

```bash
# Fork, clone, create branch
git checkout -b feat/your-feature

# Make changes, then
git commit -m "feat: add voice emotion visualization"
git push origin feat/your-feature
# Open a PR 🎉
```

**Good first issues:**
- 📖 Emotion journal screen (Hive-based, local)
- 🎤 Voice recording UI with waveform visualization
- 🌐 Settings screen (API URL, theme, language)
- 📊 Emotion history chart (weekly/monthly breakdown)
- 🧘 Breathing exercise animation integration
- 🌍 Internationalization (i18n)

---

## 🔐 Privacy

EmotionForge is designed with privacy in mind:
- No user data is stored on the backend
- The emotion journal is stored **locally** on device (Hive)
- Audio is transcribed and immediately discarded
- You control your Replicate API key

---

## 📄 License

MIT License — see [LICENSE](LICENSE)

---

## 🙏 Built With

- [FastAPI](https://fastapi.tiangolo.com) — Backend framework
- [HuggingFace Transformers](https://huggingface.co) — Emotion detection model
- [OpenAI Whisper](https://github.com/openai/whisper) — Voice transcription
- [Replicate](https://replicate.com) — Stable Diffusion XL API
- [Flutter](https://flutter.dev) — Cross-platform UI
- [Hive](https://docs.hivedb.dev) — Local journal storage

---

*EmotionForge AI — Built for healing, open for everyone.*