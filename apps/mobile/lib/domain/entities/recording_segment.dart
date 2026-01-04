class RecordingSegment {
  /// Global ayah index this segment corresponds to (1..6236)
  final int ayahIndex;

  /// Order within the recording session (0-based)
  final int order;

  /// Start time (ms) within the full recording
  final int startMs;

  /// End time (ms) within the full recording (inclusive end boundary)
  final int endMs;

  /// Optional per-ayah audio file path when recorded as separate file
  final String? filePath;

  const RecordingSegment({
    required this.ayahIndex,
    required this.order,
    required this.startMs,
    required this.endMs,
    this.filePath,
  });

  RecordingSegment copyWith({
    int? ayahIndex,
    int? order,
    int? startMs,
    int? endMs,
    String? filePath,
  }) {
    return RecordingSegment(
      ayahIndex: ayahIndex ?? this.ayahIndex,
      order: order ?? this.order,
      startMs: startMs ?? this.startMs,
      endMs: endMs ?? this.endMs,
      filePath: filePath ?? this.filePath,
    );
  }
}
