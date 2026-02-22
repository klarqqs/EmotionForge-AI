import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/app_theme.dart';
import '../widgets/input_panel.dart';
import '../widgets/emotion_orb.dart';
import '../widgets/style_selector.dart';
import '../widgets/art_result_view.dart';
import '../models/models.dart';
import '../services/api_service.dart';

class ForgeScreen extends StatefulWidget {
  const ForgeScreen({super.key});

  @override
  State<ForgeScreen> createState() => _ForgeScreenState();
}

class _ForgeScreenState extends State<ForgeScreen> {
  final _api = ApiService();
  final _textController = TextEditingController();

  ArtStyle _selectedStyle = ArtStyle.painting;
  EmotionResult? _detectedEmotion;
  ArtResult? _artResult;
  bool _isAnalyzing = false;
  bool _isGenerating = false;
  String? _errorMessage;

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  Future<void> _analyzeAndForge() async {
    final text = _textController.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _isAnalyzing = true;
      _errorMessage = null;
      _detectedEmotion = null;
      _artResult = null;
    });

    try {
      // Step 1: detect emotion
      final emotionJson = await _api.analyzeTextEmotion(text);
      final emotion = EmotionResult.fromJson(emotionJson);

      setState(() {
        _detectedEmotion = emotion;
        _isAnalyzing = false;
        _isGenerating = true;
      });

      // Step 2: generate art
      final artJson = await _api.generateArtFromText(
        text: text,
        style: _selectedStyle.value,
      );
      final art = ArtResult.fromJson(artJson);

      setState(() {
        _artResult = art;
        _isGenerating = false;
      });
    } catch (e) {
      setState(() {
        _isAnalyzing = false;
        _isGenerating = false;
        _errorMessage = 'Something went wrong. Check your API connection.\n${e.toString()}';
      });
    }
  }

  void _onStyleChanged(ArtStyle style) {
    setState(() => _selectedStyle = style);
  }

  void _reset() {
    setState(() {
      _artResult = null;
      _detectedEmotion = null;
      _errorMessage = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          _buildAppBar(),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                const SizedBox(height: 8),
                _buildTagline(),
                const SizedBox(height: 32),

                // Emotion orb (reactive to detected emotion)
                EmotionOrb(
                  emotion: _detectedEmotion?.primaryEmotion,
                  isAnimating: _isAnalyzing || _isGenerating,
                ).animate().fadeIn(duration: 600.ms),

                const SizedBox(height: 32),

                // Input panel
                InputPanel(
                  controller: _textController,
                  onForge: _analyzeAndForge,
                  isLoading: _isAnalyzing || _isGenerating,
                  loadingLabel: _isAnalyzing
                      ? 'Reading your emotion...'
                      : _isGenerating
                          ? 'Forging your art...'
                          : null,
                ).animate().slideY(begin: 0.2, duration: 500.ms, curve: Curves.easeOut),

                const SizedBox(height: 24),

                // Style selector
                StyleSelector(
                  selected: _selectedStyle,
                  onChanged: _onStyleChanged,
                ).animate().fadeIn(delay: 200.ms),

                // Error
                if (_errorMessage != null) ...[
                  const SizedBox(height: 20),
                  _buildError(_errorMessage!),
                ],

                // Emotion badge
                if (_detectedEmotion != null && _artResult == null) ...[
                  const SizedBox(height: 24),
                  _buildEmotionBadge(_detectedEmotion!),
                ],

                // Art result
                if (_artResult != null) ...[
                  const SizedBox(height: 32),
                  ArtResultView(
                    result: _artResult!,
                    emotion: _detectedEmotion!,
                    onReset: _reset,
                  ).animate().fadeIn(duration: 800.ms).slideY(begin: 0.1),
                ],
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar() {
    return SliverAppBar(
      pinned: true,
      backgroundColor: EmotionColors.background,
      surfaceTintColor: Colors.transparent,
      title: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [EmotionColors.primary, EmotionColors.secondary],
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.auto_awesome, size: 18, color: Colors.white),
          ),
          const SizedBox(width: 10),
          Text(
            'EmotionForge',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 20),
          ),
        ],
      ),
      actions: [
        IconButton(
          onPressed: () => Navigator.pushNamed(context, '/journal'),
          icon: const Icon(Icons.book_outlined, color: EmotionColors.textSecondary),
          tooltip: 'Journal',
        ),
        IconButton(
          onPressed: () => Navigator.pushNamed(context, '/settings'),
          icon: const Icon(Icons.settings_outlined, color: EmotionColors.textSecondary),
          tooltip: 'Settings',
        ),
      ],
    );
  }

  Widget _buildTagline() {
    return Text(
      'Express.\nVisualize.\nHeal.',
      style: Theme.of(context).textTheme.displayMedium?.copyWith(
            color: EmotionColors.textPrimary,
            height: 1.15,
          ),
    ).animate().fadeIn(duration: 800.ms).slideX(begin: -0.05);
  }

  Widget _buildEmotionBadge(EmotionResult emotion) {
    final color = emotionColor(emotion.primaryEmotion);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Text(emotionEmoji(emotion.primaryEmotion), style: const TextStyle(fontSize: 24)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  emotion.primaryEmotion.toUpperCase(),
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.5,
                    fontSize: 12,
                  ),
                ),
                Text(
                  '${(emotion.confidence * 100).toStringAsFixed(0)}% confidence',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildError(String message) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: EmotionColors.emotionAnger.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: EmotionColors.emotionAnger.withOpacity(0.3)),
      ),
      child: Text(
        message,
        style: const TextStyle(color: EmotionColors.emotionAnger, fontSize: 13),
      ),
    );
  }
}
