import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shimmer/shimmer.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';

class ArtResultView extends StatelessWidget {
  final ArtResult result;
  final EmotionResult emotion;
  final VoidCallback onReset;

  const ArtResultView({
    super.key,
    required this.result,
    required this.emotion,
    required this.onReset,
  });

  Color get _emotionColor => emotionColor(result.emotion);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header
        Row(
          children: [
            Text(
              emotionEmoji(result.emotion),
              style: const TextStyle(fontSize: 20),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Your ${result.emotion} expressed as ${result.style}',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontSize: 18,
                    ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Intensity bar
        _IntensityBar(intensity: emotion.confidence, color: _emotionColor),
        const SizedBox(height: 20),

        // Art image
        _ArtImage(imageUrl: result.imageUrl, color: _emotionColor),
        const SizedBox(height: 20),

        // Prompt peek (collapsible feel)
        _PromptCard(prompt: result.promptUsed),
        const SizedBox(height: 24),

        // Reflection prompt
        _ReflectionCard(emotion: result.emotion),
        const SizedBox(height: 24),

        // Actions
        _ActionRow(result: result, onReset: onReset),
      ],
    );
  }
}

class _IntensityBar extends StatelessWidget {
  final double intensity;
  final Color color;

  const _IntensityBar({required this.intensity, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'EMOTION INTENSITY',
              style: Theme.of(context).textTheme.labelSmall,
            ),
            Text(
              '${(intensity * 100).toStringAsFixed(0)}%',
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: intensity,
            backgroundColor: EmotionColors.surfaceVariant,
            valueColor: AlwaysStoppedAnimation<Color>(color),
            minHeight: 6,
          ),
        ),
      ],
    );
  }
}

class _ArtImage extends StatelessWidget {
  final String imageUrl;
  final Color color;

  const _ArtImage({required this.imageUrl, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.3),
            blurRadius: 40,
            spreadRadius: 5,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: CachedNetworkImage(
          imageUrl: imageUrl,
          fit: BoxFit.cover,
          width: double.infinity,
          placeholder: (context, url) => Shimmer.fromColors(
            baseColor: EmotionColors.surfaceVariant,
            highlightColor: EmotionColors.cardBg,
            child: Container(
              height: 360,
              color: EmotionColors.surfaceVariant,
            ),
          ),
          errorWidget: (context, url, error) => Container(
            height: 360,
            color: EmotionColors.surfaceVariant,
            child: const Center(
              child: Icon(Icons.broken_image_outlined,
                  color: EmotionColors.textMuted, size: 48),
            ),
          ),
        ),
      ),
    );
  }
}

class _PromptCard extends StatelessWidget {
  final String prompt;

  const _PromptCard({required this.prompt});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: EmotionColors.surfaceVariant,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('GENERATED PROMPT', style: Theme.of(context).textTheme.labelSmall),
          const SizedBox(height: 8),
          Text(
            prompt,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 12),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _ReflectionCard extends StatelessWidget {
  final String emotion;

  const _ReflectionCard({required this.emotion});

  String get _reflectionPrompt {
    switch (emotion.toLowerCase()) {
      case 'sadness':
        return 'Does this image resonate with how you feel? What would you want to change about it?';
      case 'anger':
        return 'Looking at this, what\'s beneath the intensity? What does your anger want you to know?';
      case 'joy':
        return 'What in your life is creating this light right now? How can you nurture it?';
      case 'fear':
        return 'What feels uncertain for you? Is there a small step that might feel safer?';
      default:
        return 'Sit with this image for a moment. What does it bring up for you?';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: EmotionColors.primary.withOpacity(0.07),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: EmotionColors.primary.withOpacity(0.2)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('💬', style: TextStyle(fontSize: 20)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              _reflectionPrompt,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: EmotionColors.textPrimary.withOpacity(0.85),
                    fontStyle: FontStyle.italic,
                    height: 1.6,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionRow extends StatelessWidget {
  final ArtResult result;
  final VoidCallback onReset;

  const _ActionRow({required this.result, required this.onReset});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: onReset,
            icon: const Icon(Icons.refresh, size: 16),
            label: const Text('New Forge'),
            style: OutlinedButton.styleFrom(
              foregroundColor: EmotionColors.textSecondary,
              side: const BorderSide(color: Color(0xFF252840)),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () => _saveToJournal(context),
            icon: const Icon(Icons.bookmark_outline, size: 16),
            label: const Text('Save to Journal'),
            style: ElevatedButton.styleFrom(
              backgroundColor: EmotionColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _saveToJournal(BuildContext context) {
    // TODO: implement Hive journal save
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Saved to your journal ✨'),
        backgroundColor: EmotionColors.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
