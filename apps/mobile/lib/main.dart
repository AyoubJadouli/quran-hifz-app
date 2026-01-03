import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/theme/app_theme.dart';
import 'presentation/screens/home/home_screen.dart';
import 'presentation/routes/app_router.dart';
import 'application/providers/audio_engine_provider.dart';
import 'core/audio/audio_engine_impl.dart';

void main() {
  final audioEngine = AudioEngineImpl();
  runApp(
    ProviderScope(
      overrides: [
        audioEngineProvider.overrideWithValue(audioEngine),
      ],
      child: const QuranHifzApp(),
    ),
  );
}

class QuranHifzApp extends StatelessWidget {
  const QuranHifzApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Quran Hifz',
      theme: AppTheme.lightTheme(),
      // darkTheme: AppTheme.darkTheme(), // Enable when toggle implemented
      themeMode: ThemeMode.light,
      routes: AppRoutes.routes(),
      initialRoute: AppRoutes.home,
      debugShowCheckedModeBanner: false,
    );
  }
}
