import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class InputPanel extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onForge;
  final bool isLoading;
  final String? loadingLabel;

  const InputPanel({
    super.key,
    required this.controller,
    required this.onForge,
    this.isLoading = false,
    this.loadingLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: EmotionColors.cardBg,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFF252840)),
        boxShadow: [
          BoxShadow(
            color: EmotionColors.primary.withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          TextField(
            controller: controller,
            maxLines: 4,
            minLines: 3,
            enabled: !isLoading,
            decoration: InputDecoration(
              hintText:
                  'How are you feeling right now?\nDescribe your emotions, thoughts, or what\'s on your mind...',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(24),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(24),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(24),
                borderSide: BorderSide.none,
              ),
              filled: true,
              fillColor: Colors.transparent,
              contentPadding: const EdgeInsets.all(20),
            ),
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Row(
              children: [
                Text(
                  loadingLabel ?? 'Share your feelings',
                  style: Theme.of(context).textTheme.labelSmall,
                ),
                const Spacer(),
                _buildForgeButton(context),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildForgeButton(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      child: ElevatedButton(
        onPressed: isLoading ? null : onForge,
        style: ElevatedButton.styleFrom(
          backgroundColor: EmotionColors.primary,
          foregroundColor: Colors.white,
          disabledBackgroundColor: EmotionColors.primary.withOpacity(0.4),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          elevation: 0,
        ),
        child: isLoading
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.auto_awesome, size: 16),
                  const SizedBox(width: 8),
                  Text(
                    'Forge Art',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ],
              ),
      ),
    );
  }
}
