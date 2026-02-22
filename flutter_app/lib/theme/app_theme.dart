import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// EmotionForge color palette — deep, therapeutic, intentional
class EmotionColors {
  // Backgrounds
  static const background = Color(0xFF0D0F14);
  static const surface = Color(0xFF151820);
  static const surfaceVariant = Color(0xFF1E2230);
  static const cardBg = Color(0xFF1A1E2A);

  // Accent
  static const primary = Color(0xFF7B68EE); // medium slate blue
  static const primaryGlow = Color(0x337B68EE);
  static const secondary = Color(0xFFE8A87C); // warm peach
  static const tertiary = Color(0xFF68D9C5); // teal

  // Text
  static const textPrimary = Color(0xFFF0EEF8);
  static const textSecondary = Color(0xFF8B89A0);
  static const textMuted = Color(0xFF4E4C60);

  // Emotion colors
  static const emotionJoy = Color(0xFFFFD166);
  static const emotionSadness = Color(0xFF6B9DC2);
  static const emotionAnger = Color(0xFFE85D75);
  static const emotionFear = Color(0xFF9B72CF);
  static const emotionDisgust = Color(0xFF6BAD8A);
  static const emotionSurprise = Color(0xFFFF9F43);
  static const emotionNeutral = Color(0xFF8B89A0);
  static const emotionLove = Color(0xFFFF7EB3);
}

Color emotionColor(String emotion) {
  switch (emotion.toLowerCase()) {
    case 'joy':
      return EmotionColors.emotionJoy;
    case 'sadness':
      return EmotionColors.emotionSadness;
    case 'anger':
      return EmotionColors.emotionAnger;
    case 'fear':
      return EmotionColors.emotionFear;
    case 'disgust':
      return EmotionColors.emotionDisgust;
    case 'surprise':
      return EmotionColors.emotionSurprise;
    case 'love':
      return EmotionColors.emotionLove;
    default:
      return EmotionColors.emotionNeutral;
  }
}

String emotionEmoji(String emotion) {
  switch (emotion.toLowerCase()) {
    case 'joy':
      return '✨';
    case 'sadness':
      return '🌧';
    case 'anger':
      return '🔥';
    case 'fear':
      return '🌑';
    case 'disgust':
      return '🌿';
    case 'surprise':
      return '⚡';
    case 'love':
      return '🌸';
    default:
      return '🌫';
  }
}

ThemeData emotionForgeTheme() {
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: EmotionColors.background,
    colorScheme: const ColorScheme.dark(
      background: EmotionColors.background,
      surface: EmotionColors.surface,
      primary: EmotionColors.primary,
      secondary: EmotionColors.secondary,
      tertiary: EmotionColors.tertiary,
      onBackground: EmotionColors.textPrimary,
      onSurface: EmotionColors.textPrimary,
      onPrimary: Colors.white,
    ),
    textTheme: GoogleFonts.plusJakartaSansTextTheme().copyWith(
      displayLarge: GoogleFonts.cormorantGaramond(
        color: EmotionColors.textPrimary,
        fontSize: 48,
        fontWeight: FontWeight.w300,
        letterSpacing: -1,
      ),
      displayMedium: GoogleFonts.cormorantGaramond(
        color: EmotionColors.textPrimary,
        fontSize: 36,
        fontWeight: FontWeight.w300,
      ),
      headlineMedium: GoogleFonts.plusJakartaSans(
        color: EmotionColors.textPrimary,
        fontSize: 22,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.3,
      ),
      bodyLarge: GoogleFonts.plusJakartaSans(
        color: EmotionColors.textPrimary,
        fontSize: 16,
        height: 1.6,
      ),
      bodyMedium: GoogleFonts.plusJakartaSans(
        color: EmotionColors.textSecondary,
        fontSize: 14,
        height: 1.5,
      ),
      labelSmall: GoogleFonts.spaceMono(
        color: EmotionColors.textMuted,
        fontSize: 11,
        letterSpacing: 1.2,
      ),
    ),
    cardTheme: CardThemeData(
      color: EmotionColors.cardBg,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: Color(0xFF252840), width: 1),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: EmotionColors.surfaceVariant,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: EmotionColors.primary, width: 1.5),
      ),
      hintStyle: GoogleFonts.plusJakartaSans(
        color: EmotionColors.textMuted,
        fontSize: 15,
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
    ),
  );
}
