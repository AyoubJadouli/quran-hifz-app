import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/repositories/recording_repository.dart';
import '../../domain/repositories/chunk_repository.dart';
import '../../core/storage/repositories/in_memory_recording_repository.dart';
import '../../core/storage/repositories/in_memory_chunk_repository.dart';
import '../../domain/repositories/quran_repository.dart';
import '../../core/storage/repositories/in_memory_quran_repository.dart';

final recordingRepositoryProvider = Provider<RecordingRepository>(
  (ref) => InMemoryRecordingRepository(),
);

final chunkRepositoryProvider = Provider<ChunkRepository>(
  (ref) => InMemoryChunkRepository(),
);

final quranRepositoryProvider = Provider<QuranRepository>(
  (ref) => InMemoryQuranRepository(),
);
