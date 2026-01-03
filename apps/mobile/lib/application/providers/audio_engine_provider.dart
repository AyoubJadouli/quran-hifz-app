import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:audio_core/src/interfaces/audio_engine.dart';

/// Application-level dependency token for the AudioEngine.
/// Do not bind to a concrete implementation here. The composition root
/// (main.dart) should override this provider with a Core implementation
/// (e.g., AudioEngineImpl) to honor Clean Architecture.
final audioEngineProvider = Provider<AudioEngine>((ref) {
  throw UnimplementedError(
    'audioEngineProvider must be overridden in ProviderScope with a concrete implementation.',
  );
});
