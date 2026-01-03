import 'dart:async';

import 'package:audio_core/src/interfaces/audio_engine.dart' as core;
import 'audio_platform.dart' as plat;

/// Core adapter that implements the AudioEngine interface by delegating to
/// the platform channel based AudioPlatform. This keeps Application depending
/// on a pure Dart interface while Core provides the implementation.
class AudioEngineImpl implements core.AudioEngine {
  final plat.AudioPlatform _platform;

  AudioEngineImpl({plat.AudioPlatform? platform})
      : _platform = platform ?? plat.AudioPlatform();

  @override
  Stream<core.PlaybackState> get playbackState => _platform.playbackState.map(
        (s) => core.PlaybackState(isPlaying: s.isPlaying, position: s.position),
      );

  @override
  Future<void> startPlayback(String filePath, {double speed = 1.0}) {
    return _platform.startPlayback(
      filePath,
      plat.PlaybackConfig(speed: speed),
    );
  }

  @override
  Future<void> pausePlayback() => _platform.pause();

  @override
  Future<void> resumePlayback() => _platform.resume();

  @override
  Future<void> stopPlayback() => _platform.stop();
}
