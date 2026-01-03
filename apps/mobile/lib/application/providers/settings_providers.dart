import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Memorization plan ordering
enum QuranOrder { standard, chronological }

/// UI/content configuration chosen by the user
@immutable
class MemorizationConfig {
  final int chunkSize; // number of ayat per chunk
  final String primaryLang; // e.g., 'ar'
  final String secondaryLang; // e.g., 'en'
  final QuranOrder order;

  const MemorizationConfig({
    required this.chunkSize,
    required this.primaryLang,
    required this.secondaryLang,
    required this.order,
  });

  const MemorizationConfig.defaultConfig()
      : chunkSize = 5,
        primaryLang = 'ar',
        secondaryLang = 'en',
        order = QuranOrder.standard;

  MemorizationConfig copyWith({
    int? chunkSize,
    String? primaryLang,
    String? secondaryLang,
    QuranOrder? order,
  }) {
    return MemorizationConfig(
      chunkSize: chunkSize ?? this.chunkSize,
      primaryLang: primaryLang ?? this.primaryLang,
      secondaryLang: secondaryLang ?? this.secondaryLang,
      order: order ?? this.order,
    );
  }
}

class ConfigNotifier extends StateNotifier<MemorizationConfig> {
  ConfigNotifier() : super(const MemorizationConfig.defaultConfig());

  void setChunkSize(int size) {
    if (size < 1) return;
    state = state.copyWith(chunkSize: size);
  }

  void setPrimaryLang(String code) {
    state = state.copyWith(primaryLang: code);
  }

  void setSecondaryLang(String code) {
    state = state.copyWith(secondaryLang: code);
  }

  void setOrder(QuranOrder order) {
    state = state.copyWith(order: order);
  }
}

/// Global provider for config
final configProvider =
    StateNotifierProvider<ConfigNotifier, MemorizationConfig>(
  (ref) => ConfigNotifier(),
);

/// Recording page text display modes
enum RecordingDisplayMode {
  arabicOnly,
  transliterationOnly,
  both,
}

/// User setting for Recording display mode (UI-level)
final recordingDisplayModeProvider =
    StateProvider<RecordingDisplayMode>((ref) => RecordingDisplayMode.arabicOnly);

/// Playback speed multiplier (e.g., 0.5x, 1.0x, 1.25x, 1.5x, 2.0x)
final playbackSpeedProvider = StateProvider<double>((ref) => 1.0);

/// Ayah repetitions per verse during playback/recitation
final ayahRepetitionsProvider = StateProvider<int>((ref) => 1);
