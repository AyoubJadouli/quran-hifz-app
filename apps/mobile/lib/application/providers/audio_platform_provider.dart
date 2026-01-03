import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/audio/audio_platform.dart';

/// Provider for platform-channel based AudioPlatform (recording/playback controls).
/// This is a lightweight wrapper over MethodChannel/EventChannel.
/// Presentation/Application layers depend on this via DI.
final audioPlatformProvider = Provider<AudioPlatform>((ref) {
  return AudioPlatform();
});
