import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'theme/app_theme.dart';
import 'screens/forge_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  // Register Hive adapters here when generated
  // Hive.registerAdapter(JournalEntryAdapter());
  await Hive.openBox('journal');
  runApp(const EmotionForgeApp());
}

class EmotionForgeApp extends StatelessWidget {
  const EmotionForgeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EmotionForge AI',
      debugShowCheckedModeBanner: false,
      theme: emotionForgeTheme(),
      initialRoute: '/',
      routes: {
        '/': (context) => const ForgeScreen(),
        // '/journal': (context) => const JournalScreen(),
        // '/settings': (context) => const SettingsScreen(),
      },
    );
  }
}
