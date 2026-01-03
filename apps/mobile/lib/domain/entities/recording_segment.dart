class RecordingSegment {
  /// Global ayah index this segment corresponds to (1..6236)
  final int ayahIndex;

  /// Order within the recording session (0-based)
  final int order;

  /// Start time (ms) within the full recording
  final int startMs;

  /// End time (ms) within the full recording (inclusive end boundary)
  final int endMs;

  const RecordingSegment({
    required this.ayahIndex,
    required this.order,
    required this.startMs,
    required this.endMs,
  });

  RecordingSegment copyWith({
    int? ayahIndex,
    int? order,
    int? startMs,
    int? endMs,
  }) {
    return RecordingSegment(
      ayahIndex: ayahIndex ?? this.ayahIndex,
      order: order ?? this.order,
      startMs: startMs ?? this.startMs,
      endMs: endMs ?? this.endMs,
    );
  }
}
