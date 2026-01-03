import 'package:flutter/material.dart';
import '../screens/home/home_screen.dart';
import '../screens/recording/recording_page.dart';
import '../screens/playback/playback_screen.dart';
import '../screens/settings/settings_screen.dart';
import '../screens/progress/progress_screen.dart';
import '../screens/chunking/chunk_selection_screen.dart';
import '../screens/chunking/chunk_list_screen.dart';

class AppRoutes {
  static const home = '/';
  static const recording = '/recording';
  static const playback = '/playback';
  static const settings = '/settings';
  static const progress = '/progress';
  static const chunkSelect = '/chunk/select';
  static const chunks = '/chunks';

  static Map<String, WidgetBuilder> routes() => {
        home: (_) => const HomeScreen(),
        recording: (_) => const RecordingPage(),
        playback: (_) => const PlaybackScreen(),
        settings: (_) => const SettingsScreen(),
        progress: (_) => const ProgressScreen(),
        chunkSelect: (_) => const ChunkSelectionScreen(),
        chunks: (_) => const ChunkListScreen(),
      };
}
