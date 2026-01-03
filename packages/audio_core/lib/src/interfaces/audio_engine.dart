/// Platform-implemented audio engine contract (implemented via platform channels).
///
/// This interface is depended on by the Application layer. Concrete implementations
/// live in Core/Infrastructure and are injected via DI.
class PlaybackState {
  final bool isPlaying;
  final Duration position;
  const PlaybackState({required this.isPlaying, required this.position});
}

abstract class AudioEngine {
  /// Playback progress/state stream.
  Stream<PlaybackState> get playbackState;

  /// Start playback of a local file path with optional speed (1.0 = normal).
  Future<void> startPlayback(String filePath, {double speed = 1.0});

  Future<void> pausePlayback();
  Future<void> resumePlayback();
  Future<void> stopPlayback();
}
