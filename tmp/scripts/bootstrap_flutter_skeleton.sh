#!/usr/bin/env bash
set -euo pipefail

echo "Scaffolding Flutter/Dart app layers (Dart side only)..."

# Ensure base dirs exist
mkdir -p apps/mobile/lib/presentation/{theme,routes}
mkdir -p apps/mobile/lib/presentation/screens/{home,recording,playback,settings,progress}
mkdir -p apps/mobile/lib/presentation/widgets/audio
mkdir -p apps/mobile/lib/application/audio/{providers,use_cases}
mkdir -p apps/mobile/lib/core/audio
mkdir -p apps/mobile/lib/domain/{entities,value_objects,repositories,failures}
mkdir -p packages/audio_core/lib/src/interfaces
mkdir -p packages/quran_data/lib/src/{models,services}

# 1) audio_core package pubspec and interface
cat > packages/audio_core/pubspec.yaml <<'EOF'
name: audio_core
description: Audio engine interface for Quran Hifz app (pure Dart interface package).
publish_to: "none"
version: 0.0.1

environment:
  sdk: ">=3.0.0 <4.0.0"

dependencies: {}

dev_dependencies:
  lints: ^3.0.0
  test: ^1.25.0
EOF

cat > packages/audio_core/lib/src/interfaces/audio_engine.dart <<'EOF'
/// Platform-implemented audio engine contract (implemented via platform channels).
abstract class AudioEngine {
  Future<void> startPlayback(String filePath, {double speed = 1.0});
  Future<void> pausePlayback();
  Future<void> resumePlayback();
  Future<void> stopPlayback();
}
EOF

# 2) quran_data sample models/services
cat > packages/quran_data/lib/src/models/quran_ayah.dart <<'EOF'
class QuranAyah {
  final int globalIndex; // 1..6236
  final int surah;
  final int ayahInSurah;
  final String arabicText;

  const QuranAyah({
    required this.globalIndex,
    required this.surah,
    required this.ayahInSurah,
    required this.arabicText,
  });
}
EOF

cat > packages/quran_data/lib/src/services/quran_repository.dart <<'EOF'
import '../models/quran_ayah.dart';

/// Minimal repository to access Quran text (in-memory or local source).
abstract class QuranRepository {
  Future<QuranAyah?> getAyahByGlobalIndex(int index);
}
EOF

# 3) Domain layer (pure Dart)
cat > apps/mobile/lib/domain/value_objects/either.dart <<'EOF'
sealed class Either<L, R> {
  const Either();
  T fold<T>(T Function(L l) leftFn, T Function(R r) rightFn);
  bool get isLeft => this is Left<L, R>;
  bool get isRight => this is Right<L, R>;
}

final class Left<L, R> extends Either<L, R> {
  final L value;
  const Left(this.value);
  @override
  T fold<T>(T Function(L l) leftFn, T Function(R r) rightFn) => leftFn(value);
}

final class Right<L, R> extends Either<L, R> {
  final R value;
  const Right(this.value);
  @override
  T fold<T>(T Function(L l) leftFn, T Function(R r) rightFn) => rightFn(value);
}
EOF

cat > apps/mobile/lib/domain/failures/failure.dart <<'EOF'
abstract class Failure {
  final String message;
  const Failure(this.message);
  @override
  String toString() => '$runtimeType: $message';
}

class NotFoundFailure extends Failure {
  const NotFoundFailure(String message) : super(message);
}

class ValidationFailure extends Failure {
  const ValidationFailure(String message) : super(message);
}

class UnexpectedFailure extends Failure {
  const UnexpectedFailure(String message) : super(message);
}
EOF

cat > apps/mobile/lib/domain/value_objects/ayah_range.dart <<'EOF'
class AyahRange {
  final int start; // global index
  final int end;   // global index

  AyahRange._(this.start, this.end);

  factory AyahRange.create(int start, int end) {
    if (start < 1 || end > 6236) {
      throw ArgumentError('AyahRange out of bounds');
    }
    if (end < start) {
      throw ArgumentError('AyahRange invalid: end < start');
    }
    return AyahRange._(start, end);
  }
}
EOF

cat > apps/mobile/lib/domain/entities/chunk.dart <<'EOF'
class Chunk {
  final String id;
  final int startVerse; // global index
  final int endVerse;   // global index

  const Chunk({required this.id, required this.startVerse, required this.endVerse});

  Chunk copyWith({String? id, int? startVerse, int? endVerse}) {
    return Chunk(
      id: id ?? this.id,
      startVerse: startVerse ?? this.startVerse,
      endVerse: endVerse ?? this.endVerse,
    );
  }
}
EOF

cat > apps/mobile/lib/domain/entities/recording.dart <<'EOF'
class Recording {
  final String id;
  final String filePath;
  final Duration duration;

  const Recording({required this.id, required this.filePath, required this.duration});
}
EOF

cat > apps/mobile/lib/domain/repositories/recording_repository.dart <<'EOF'
import '../entities/recording.dart';
import '../failures/failure.dart';
import '../value_objects/either.dart';

abstract class RecordingRepository {
  Future<Either<Failure, Recording>> getById(String id);
  Future<Either<Failure, List<Recording>>> getAll();
  Future<Either<Failure, void>> save(Recording recording);
}
EOF

# 4) Core - platform channel contract
cat > apps/mobile/lib/core/audio/audio_platform.dart <<'EOF'
import 'package:flutter/services.dart';

class PlaybackConfig {
  final double speed;
  final int verseRepetitions;
  final int chunkRepetitions;
  const PlaybackConfig({
    this.speed = 1.0,
    this.verseRepetitions = 1,
    this.chunkRepetitions = 1,
  });

  Map<String, dynamic> toMap() => {
    'speed': speed,
    'verseRepetitions': verseRepetitions,
    'chunkRepetitions': chunkRepetitions,
  };
}

class PlaybackState {
  final bool isPlaying;
  final Duration position;
  const PlaybackState({required this.isPlaying, required this.position});
}

class AudioPlatform {
  static const MethodChannel _channel = MethodChannel('com.quranahifz.audio');
  static const EventChannel _events = EventChannel('com.quranahifz.audio/events');

  Stream<PlaybackState> get playbackState =>
      _events.receiveBroadcastStream().map((dynamic event) {
        final map = Map<String, dynamic>.from(event as Map);
        return PlaybackState(
          isPlaying: map['isPlaying'] == true,
          position: Duration(milliseconds: (map['positionMs'] ?? 0) as int),
        );
      });

  Future<void> startPlayback(String filePath, PlaybackConfig config) async {
    await _channel.invokeMethod('startPlayback', {
      'filePath': filePath,
      ...config.toMap(),
    });
  }

  Future<void> pause() => _channel.invokeMethod('pause');
  Future<void> resume() => _channel.invokeMethod('resume');
  Future<void> stop() => _channel.invokeMethod('stop');
}
EOF

# 5) Application layer - provider
cat > apps/mobile/lib/application/audio/providers/playback_provider.dart <<'EOF'
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/audio/audio_platform.dart';

class PlaybackViewState {
  final bool isPlaying;
  final Duration position;
  const PlaybackViewState({required this.isPlaying, required this.position});

  PlaybackViewState copyWith({bool? isPlaying, Duration? position}) => 
    PlaybackViewState(
      isPlaying: isPlaying ?? this.isPlaying,
      position: position ?? this.position,
    );

  const PlaybackViewState.initial() : isPlaying = false, position = Duration.zero;
}

final audioPlatformProvider = Provider<AudioPlatform>((ref) => AudioPlatform());

class PlaybackNotifier extends StateNotifier<PlaybackViewState> {
  final AudioPlatform _audio;
  PlaybackNotifier(this._audio) : super(const PlaybackViewState.initial()) {
    _audio.playbackState.listen((s) {
      state = state.copyWith(isPlaying: s.isPlaying, position: s.position);
    });
  }

  Future<void> start(String filePath) async {
    await _audio.startPlayback(filePath, const PlaybackConfig());
  }

  Future<void> pause() => _audio.pause();
  Future<void> resume() => _audio.resume();
  Future<void> stop() => _audio.stop();
}

final playbackProvider = StateNotifierProvider<PlaybackNotifier, PlaybackViewState>((ref) {
  final audio = ref.read(audioPlatformProvider);
  return PlaybackNotifier(audio);
});
EOF

# 6) Presentation layer - theme, router, screens, widgets
cat > apps/mobile/lib/presentation/theme/app_theme.dart <<'EOF'
import 'package:flutter/material.dart';

class AppTheme {
  static ThemeData light() {
    return ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
      useMaterial3: true,
    );
  }
}
EOF

cat > apps/mobile/lib/presentation/routes/app_router.dart <<'EOF'
import 'package:flutter/material.dart';
import '../screens/home/home_screen.dart';
import '../screens/recording/recording_screen.dart';
import '../screens/playback/playback_screen.dart';
import '../screens/settings/settings_screen.dart';
import '../screens/progress/progress_screen.dart';

class AppRoutes {
  static const home = '/';
  static const recording = '/recording';
  static const playback = '/playback';
  static const settings = '/settings';
  static const progress = '/progress';

  static Map<String, WidgetBuilder> routes() => {
        home: (_) => const HomeScreen(),
        recording: (_) => const RecordingScreen(),
        playback: (_) => const PlaybackScreen(),
        settings: (_) => const SettingsScreen(),
        progress: (_) => const ProgressScreen(),
      };
}
EOF

cat > apps/mobile/lib/presentation/screens/home/home_screen.dart <<'EOF'
import 'package:flutter/material.dart';
import '../../routes/app_router.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Quran Hifz')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ListTile(
            leading: const Icon(Icons.mic),
            title: const Text('Recording'),
            onTap: () => Navigator.pushNamed(context, AppRoutes.recording),
          ),
          ListTile(
            leading: const Icon(Icons.play_arrow),
            title: const Text('Playback'),
            onTap: () => Navigator.pushNamed(context, AppRoutes.playback),
          ),
          ListTile(
            leading: const Icon(Icons.trending_up),
            title: const Text('Progress'),
            onTap: () => Navigator.pushNamed(context, AppRoutes.progress),
          ),
          ListTile(
            leading: const Icon(Icons.settings),
            title: const Text('Settings'),
            onTap: () => Navigator.pushNamed(context, AppRoutes.settings),
          ),
        ],
      ),
    );
  }
}
EOF

cat > apps/mobile/lib/presentation/screens/recording/recording_screen.dart <<'EOF'
import 'package:flutter/material.dart';

class RecordingScreen extends StatelessWidget {
  const RecordingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      appBar: AppBar(title: Text('Recording')),
      body: Center(child: Text('Recording UI (to be implemented)')),
    );
  }
}
EOF

cat > apps/mobile/lib/presentation/screens/playback/playback_screen.dart <<'EOF'
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../widgets/audio/playback_controls.dart';
import '../../../application/audio/providers/playback_provider.dart';

class PlaybackScreen extends ConsumerWidget {
  const PlaybackScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(playbackProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Playback')),
      body: Column(
        children: [
          const SizedBox(height: 24),
          Text('Position: ${state.position.inSeconds}s'),
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: PlaybackControls(
              onPlay: () async {
                // Sample: start with a placeholder local path; native impl will handle or no-op.
                await ref.read(playbackProvider.notifier).start('/path/to/sample.m4a');
              },
              onPause: () => ref.read(playbackProvider.notifier).pause(),
              onResume: () => ref.read(playbackProvider.notifier).resume(),
              onStop: () => ref.read(playbackProvider.notifier).stop(),
            ),
          ),
        ],
      ),
    );
  }
}
EOF

cat > apps/mobile/lib/presentation/screens/settings/settings_screen.dart <<'EOF'
import 'package:flutter/material.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      appBar: AppBar(title: Text('Settings')),
      body: Center(child: Text('Settings UI (to be implemented)')),
    );
  }
}
EOF

cat > apps/mobile/lib/presentation/screens/progress/progress_screen.dart <<'EOF'
import 'package:flutter/material.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      appBar: AppBar(title: Text('Progress')),
      body: Center(child: Text('Progress UI (to be implemented)')),
    );
  }
}
EOF

cat > apps/mobile/lib/presentation/widgets/audio/playback_controls.dart <<'EOF'
import 'package:flutter/material.dart';

class PlaybackControls extends StatelessWidget {
  final Future<void> Function() onPlay;
  final Future<void> Function() onPause;
  final Future<void> Function() onResume;
  final Future<void> Function() onStop;

  const PlaybackControls({
    super.key,
    required this.onPlay,
    required this.onPause,
    required this.onResume,
    required this.onStop,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(icon: const Icon(Icons.play_arrow), onPressed: onPlay),
        IconButton(icon: const Icon(Icons.pause), onPressed: onPause),
        IconButton(icon: const Icon(Icons.play_circle_outline), onPressed: onResume),
        IconButton(icon: const Icon(Icons.stop), onPressed: onStop),
      ],
    );
  }
}
EOF

# 7) App entrypoint
cat > apps/mobile/lib/main.dart <<'EOF'
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'presentation/routes/app_router.dart';
import 'presentation/theme/app_theme.dart';

void main() {
  runApp(const ProviderScope(child: QuranHifzApp()));
}

class QuranHifzApp extends StatelessWidget {
  const QuranHifzApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Quran Hifz',
      theme: AppTheme.light(),
      routes: AppRoutes.routes(),
      initialRoute: AppRoutes.home,
    );
  }
}
EOF

echo "Dart-side scaffolding complete."
