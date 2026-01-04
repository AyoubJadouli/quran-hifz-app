import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'playback_provider.dart';
import '../../providers/recording_state_provider.dart';
import '../../providers/recordings_providers.dart';
import '../../providers/repository_providers.dart';

import '../../../domain/entities/recording.dart';
import '../../../domain/entities/recording_segment.dart';

/// Event emitted when playback crosses into a new ayah segment.
class PlaybackAyahEvent {
  final int surahNumber;
  final int ayahInSurah;
  final int globalAyahIndex;
  final int order; // 0-based within recording range

  const PlaybackAyahEvent({
    required this.surahNumber,
    required this.ayahInSurah,
    required this.globalAyahIndex,
    required this.order,
  });
}

/// Maps playback position -> current ayah using the active recording's segments.
/// Emits a new event only when the segment (ayah) changes.
final playbackAyahEventsProvider =
    StreamProvider.autoDispose<PlaybackAyahEvent?>((ref) {
  final controller = StreamController<PlaybackAyahEvent?>.broadcast();

  Recording? activeRecording;
  bool resolving = false;
  int? lastGlobalSegmentAyahIndex;

  Future<void> resolveActiveRecording() async {
    if (resolving) return;
    resolving = true;
    try {
      final lastPath = ref.read(lastRecordingPathProvider);
      if (lastPath == null) {
        activeRecording = null;
        return;
      }

      // Try cached list first
      List<Recording>? list = ref.read(recordingsListProvider).asData?.value;

      // Fallback to repository if list not ready
      if (list == null) {
        final repo = ref.read(recordingRepositoryProvider);
        final res = await repo.getAll();
        list = res.fold((_) => null, (r) => r);
      }

      if (list == null) return;
      final rec = list.where((r) => r.localPath == lastPath).toList();
      activeRecording = rec.isNotEmpty ? rec.first : null;
    } finally {
      resolving = false;
    }
  }

  // If user switches active file path, reset and re-resolve
  ref.listen<String?>(lastRecordingPathProvider, (prev, next) {
    activeRecording = null;
    lastGlobalSegmentAyahIndex = null;
  });

  // Listen to playback updates and emit ayah events
  ref.listen<PlaybackViewState>(playbackProvider, (prev, next) async {
    if (!next.isPlaying) return;

    if (activeRecording == null && !resolving) {
      await resolveActiveRecording();
    }
    final rec = activeRecording;
    if (rec == null || rec.segments.isEmpty) return;

    final posMs = next.position.inMilliseconds;

    // Find current segment at playback position
    RecordingSegment? seg;
    for (final s in rec.segments) {
      if (posMs >= s.startMs && posMs <= s.endMs) {
        seg = s;
        break;
      }
    }
    if (seg == null) return;

    // Only emit when the segment changes
    if (lastGlobalSegmentAyahIndex == seg.ayahIndex) return;
    lastGlobalSegmentAyahIndex = seg.ayahIndex;

    final ayahInSurah =
        (rec.startAyah + seg.order).clamp(rec.startAyah, rec.endAyah);

    controller.add(PlaybackAyahEvent(
      surahNumber: rec.surahNumber,
      ayahInSurah: ayahInSurah,
      globalAyahIndex: seg.ayahIndex,
      order: seg.order,
    ));
  });

  ref.onDispose(() async {
    await controller.close();
  });

  return controller.stream;
});
