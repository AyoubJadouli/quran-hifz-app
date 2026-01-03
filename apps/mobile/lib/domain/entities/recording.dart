import 'package:equatable/equatable.dart';
import '../value_objects/ayah_range.dart';
import 'recording_segment.dart';

enum RecordingSource { microphone, imported }

class Recording extends Equatable {
  final String id;
  final String name;
  final DateTime createdAt;
  final Duration duration;
  final String localPath; // Renamed from filePath for clarity
  final String? cloudUrl;
  final bool isFavorite;
  final bool isSynced;
  final int surahNumber;
  final int startAyah;
  final int endAyah;
  final RecordingSource source;
  final AyahRange? ayahRange;
  final List<RecordingSegment> segments;

  const Recording({
    required this.id,
    required this.name,
    required this.createdAt,
    required this.duration,
    required this.localPath,
    this.cloudUrl,
    required this.isFavorite,
    required this.isSynced,
    required this.surahNumber,
    required this.startAyah,
    required this.endAyah,
    required this.source,
    this.ayahRange,
    this.segments = const [],
  });

  Recording copyWith({
    String? id,
    String? name,
    DateTime? createdAt,
    Duration? duration,
    String? localPath,
    String? cloudUrl,
    bool? isFavorite,
    bool? isSynced,
    int? surahNumber,
    int? startAyah,
    int? endAyah,
    RecordingSource? source,
    AyahRange? ayahRange,
    List<RecordingSegment>? segments,
  }) {
    return Recording(
      id: id ?? this.id,
      name: name ?? this.name,
      createdAt: createdAt ?? this.createdAt,
      duration: duration ?? this.duration,
      localPath: localPath ?? this.localPath,
      cloudUrl: cloudUrl ?? this.cloudUrl,
      isFavorite: isFavorite ?? this.isFavorite,
      isSynced: isSynced ?? this.isSynced,
      surahNumber: surahNumber ?? this.surahNumber,
      startAyah: startAyah ?? this.startAyah,
      endAyah: endAyah ?? this.endAyah,
      source: source ?? this.source,
      ayahRange: ayahRange ?? this.ayahRange,
      segments: segments ?? this.segments,
    );
  }

  @override
  List<Object?> get props => [
    id, name, createdAt, duration, localPath, cloudUrl, isFavorite, isSynced,
    surahNumber, startAyah, endAyah, source, ayahRange, segments
  ];
}
