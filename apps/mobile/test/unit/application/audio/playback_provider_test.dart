import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quran_hifz_mobile/application/audio/providers/playback_provider.dart';
import 'package:quran_hifz_mobile/core/audio/audio_platform.dart';

class _FakeAudioPlatform extends AudioPlatform {
  final _controller = StreamController<PlaybackState>.broadcast();
  @override
  Stream<PlaybackState> get playbackState => _controller.stream;

  Future<void> emit(bool isPlaying, int ms) async {
    _controller.add(PlaybackState(isPlaying: isPlaying, position: Duration(milliseconds: ms)));
    await Future<void>.delayed(const Duration(milliseconds: 1));
  }

  @override
  Future<void> startPlayback(String filePath, PlaybackConfig config) async {
    await emit(true, 0);
  }

  @override
  Future<void> pause() async {
    await emit(false, 0);
  }

  @override
  Future<void> resume() async {
    await emit(true, 500);
  }

  @override
  Future<void> stop() async {
    await emit(false, 0);
  }
}

void main() {
  test('Playback initial state and transitions', () async {
    final fake = _FakeAudioPlatform();

    final container = ProviderContainer(
      overrides: [
        audioPlatformProvider.overrideWithValue(fake),
      ],
    );
    addTearDown(container.dispose);

    final notifier = container.read(playbackProvider.notifier);

    // Initial state
    expect(container.read(playbackProvider).isPlaying, false);
    expect(container.read(playbackProvider).position, Duration.zero);

    // Start
    await notifier.start('/tmp/fake.m4a');
    expect(container.read(playbackProvider).isPlaying, true);

    // Pause
    await notifier.pause();
    expect(container.read(playbackProvider).isPlaying, false);

    // Resume
    await notifier.resume();
    expect(container.read(playbackProvider).isPlaying, true);

    // Stop
    await notifier.stop();
    expect(container.read(playbackProvider).isPlaying, false);
  });
}
