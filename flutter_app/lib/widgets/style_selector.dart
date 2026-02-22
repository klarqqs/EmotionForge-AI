import 'package:flutter/material.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';

class StyleSelector extends StatelessWidget {
  final ArtStyle selected;
  final ValueChanged<ArtStyle> onChanged;

  const StyleSelector({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'ART STYLE',
          style: Theme.of(context).textTheme.labelSmall,
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: ArtStyle.values.map((style) {
              final isSelected = style == selected;
              return Padding(
                padding: const EdgeInsets.only(right: 10),
                child: GestureDetector(
                  onTap: () => onChanged(style),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? EmotionColors.primary.withOpacity(0.15)
                          : EmotionColors.surfaceVariant,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected
                            ? EmotionColors.primary
                            : const Color(0xFF252840),
                        width: isSelected ? 1.5 : 1,
                      ),
                    ),
                    child: Text(
                      style.label,
                      style: TextStyle(
                        color: isSelected
                            ? EmotionColors.primary
                            : EmotionColors.textSecondary,
                        fontSize: 13,
                        fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}
