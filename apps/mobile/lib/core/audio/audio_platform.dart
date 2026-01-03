import 'package:flutter/foundation.dart' show kIsWeb;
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

/// Platform audio facade (MethodChannel/EventChannel on mobile).
/// On web, provides safe no-op implementations to avoid MissingPluginException.
class AudioPlatform {
  static const MethodChannel _channel = MethodChannel('com.quranahifz.audio');
  static const EventChannel _events = EventChannel('com.quranahifz.audio/events');

  Stream<PlaybackState> get playbackState {
    if (kIsWeb) {
      // No EventChannel on web – expose an inert stream
      return const Stream<PlaybackState>.empty();
    }
    return _events.receiveBroadcastStream().map((dynamic event) {
      final map = Map<String, dynamic>.from(event as Map);
      return PlaybackState(
        isPlaying: map['isPlaying'] == true,
        position: Duration(milliseconds: (map['positionMs'] ?? 0) as int),
      );
    });
  }

  Future<void> startPlayback(String filePath, PlaybackConfig config) async {
    if (kIsWeb) return;
    await _channel.invokeMethod('startPlayback', {
      'filePath': filePath,
      ...config.toMap(),
    });
  }

  Future<void> pause() async {
    if (kIsWeb) return;
    await _channel.invokeMethod('pause');
  }

  Future<void> resume() async {
    if (kIsWeb) return;
    await _channel.invokeMethod('resume');
  }

  Future<void> stop() async {
    if (kIsWeb) return;
    await _channel.invokeMethod('stop');
  }

  // Recording controls (native implementations on iOS/Android)
  Future<void> startRecording(String filePath) async {
    if (kIsWeb) return;
    await _channel.invokeMethod('startRecording', {
      'filePath': filePath,
    });
  }

  Future<void> stopRecording() async {
    if (kIsWeb) return;
    await _channel.invokeMethod('stopRecording');
  }

  // Optional recording pause/resume (may be unimplemented on some platforms)
  Future<void> pauseRecording() async {
    if (kIsWeb) return;
    try {
      await _channel.invokeMethod('pauseRecording');
    } catch (_) {
      // Not implemented on platform; ignore
    }
  }

  Future<void> resumeRecording() async {
    if (kIsWeb) return;
    try {
      await _channel.invokeMethod('resumeRecording');
    } catch (_) {
      // Not implemented on platform; ignore
    }
  }
}
