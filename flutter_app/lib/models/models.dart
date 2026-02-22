import 'package:hive/hive.dart';

// ─── Emotion Result ────────────────────────────────────────────────
class EmotionResult {
  final String primaryEmotion;
  final double confidence;
  final Map<String, double> allScores;
  final String? inputText;

  EmotionResult({
    required this.primaryEmotion,
    required this.confidence,
    required this.allScores,
    this.inputText,
  });

  factory EmotionResult.fromJson(Map<String, dynamic> json) {
    return EmotionResult(
      primaryEmotion: json['primary_emotion'] as String,
      confidence: (json['confidence'] as num).toDouble(),
      allScores: (json['all_scores'] as Map<String, dynamic>).map(
        (k, v) => MapEntry(k, (v as num).toDouble()),
      ),
      inputText: json['input_text'] as String?,
    );
  }
}

// ─── Art Generation Result ─────────────────────────────────────────
class ArtResult {
  final String imageUrl;
  final bool isAnimation;
  final String emotion;
  final String style;
  final String promptUsed;
  final double intensity;
  final DateTime createdAt;

  ArtResult({
    required this.imageUrl,
    required this.isAnimation,
    required this.emotion,
    required this.style,
    required this.promptUsed,
    required this.intensity,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory ArtResult.fromJson(Map<String, dynamic> json) {
    return ArtResult(
      imageUrl: json['image_url'] as String,
      isAnimation: json['is_animation'] as bool,
      emotion: json['emotion'] as String,
      style: json['style'] as String,
      promptUsed: json['prompt_used'] as String,
      intensity: (json['intensity'] as num).toDouble(),
    );
  }
}

// ─── Journal Entry (Hive persisted) ───────────────────────────────
@HiveType(typeId: 0)
class JournalEntry extends HiveObject {
  @HiveField(0)
  final String imageUrl;

  @HiveField(1)
  final String emotion;

  @HiveField(2)
  final String style;

  @HiveField(3)
  final double intensity;

  @HiveField(4)
  final String? note;

  @HiveField(5)
  final DateTime createdAt;

  @HiveField(6)
  final String? inputText;

  JournalEntry({
    required this.imageUrl,
    required this.emotion,
    required this.style,
    required this.intensity,
    this.note,
    required this.createdAt,
    this.inputText,
  });

  factory JournalEntry.fromArtResult(ArtResult result, {String? note}) {
    return JournalEntry(
      imageUrl: result.imageUrl,
      emotion: result.emotion,
      style: result.style,
      intensity: result.intensity,
      note: note,
      createdAt: result.createdAt,
      inputText: result.promptUsed,
    );
  }
}

// ─── Art Style ─────────────────────────────────────────────────────
enum ArtStyle {
  painting('painting', '🎨 Painting'),
  watercolor('watercolor', '💧 Watercolor'),
  sketch('sketch', '✏️ Sketch'),
  abstract('abstract', '🌀 Abstract'),
  animation('animation', '🎬 Animation');

  const ArtStyle(this.value, this.label);
  final String value;
  final String label;
}
