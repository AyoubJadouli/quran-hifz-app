import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:audio_core/src/interfaces/audio_engine.dart';
import '../../providers/audio_engine_provider.dart';

class PlaybackViewState {
  final bool isPlaying;
  final Duration position;
  const PlaybackViewState({required this.isPlaying, required this.position});

  PlaybackViewState copyWith({bool? isPlaying, Duration? position}) =>
      PlaybackViewState(
        isPlaying: isPlaying ?? this.isPlaying,
        position: position ?? this.position,
      );

  const PlaybackViewState.initial()
      : isPlaying = false,
        position = Duration.zero;
}

class PlaybackNotifier extends StateNotifier<PlaybackViewState> {
  final AudioEngine _audio;
  late final StreamSubscription _sub;

  PlaybackNotifier(this._audio) : super(const PlaybackViewState.initial()) {
    _sub = _audio.playbackState.listen((s) {
      state = state.copyWith(isPlaying: s.isPlaying, position: s.position);
    });
  }

  Future<void> start(String filePath, {double speed = 1.0}) async {
    await _audio.startPlayback(filePath, speed: speed);
  }

  Future<void> pause() => _audio.pausePlayback();
  Future<void> resume() => _audio.resumePlayback();
  Future<void> stop() => _audio.stopPlayback();

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}

final playbackProvider =
    StateNotifierProvider<PlaybackNotifier, PlaybackViewState>((ref) {
  final audio = ref.read(audioEngineProvider);
  return PlaybackNotifier(audio);
});
