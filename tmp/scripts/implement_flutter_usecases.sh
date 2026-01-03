#!/usr/bin/env bash
set -euo pipefail

echo "Implementing Flutter application use cases and providers, plus missing domain repositories..."

# 0) Ensure directories exist
mkdir -p \
  apps/mobile/lib/application/audio/use_cases \
  apps/mobile/lib/application/chunking/{providers,use_cases} \
  apps/mobile/lib/application/progress/{providers,use_cases} \
  apps/mobile/lib/application/sync/{providers,use_cases} \
  apps/mobile/lib/domain/repositories

# 1) Domain: ChunkRepository (interface)
cat > apps/mobile/lib/domain/repositories/chunk_repository.dart <<'EOF'
import '../entities/chunk.dart';
import '../failures/failure.dart';
import '../value_objects/either.dart';

abstract class ChunkRepository {
  Future<Either<Failure, Chunk>> getById(String id);
  Future<Either<Failure, List<Chunk>>> getAll();
  Future<Either<Failure, void>> save(Chunk chunk);
  Future<Either<Failure, void>> delete(String id);
}
EOF

# 2) Application: AUDIO use cases
cat > apps/mobile/lib/application/audio/use_cases/start_playback.dart <<'EOF'
import '../../../core/audio/audio_platform.dart';

class StartPlayback {
  final AudioPlatform _audio;
  StartPlayback(this._audio);

  Future<void> execute(String filePath, {PlaybackConfig? config}) {
    return _audio.startPlayback(filePath, config ?? const PlaybackConfig());
  }
}
EOF

cat > apps/mobile/lib/application/audio/use_cases/pause_playback.dart <<'EOF'
import '../../../core/audio/audio_platform.dart';

class PausePlayback {
  final AudioPlatform _audio;
  PausePlayback(this._audio);

  Future<void> execute() => _audio.pause();
}
EOF

cat > apps/mobile/lib/application/audio/use_cases/resume_playback.dart <<'EOF'
import '../../../core/audio/audio_platform.dart';

class ResumePlayback {
  final AudioPlatform _audio;
  ResumePlayback(this._audio);

  Future<void> execute() => _audio.resume();
}
EOF

cat > apps/mobile/lib/application/audio/use_cases/stop_playback.dart <<'EOF'
import '../../../core/audio/audio_platform.dart';

class StopPlayback {
  final AudioPlatform _audio;
  StopPlayback(this._audio);

  Future<void> execute() => _audio.stop();
}
EOF

# 3) Application: CHUNKING provider + use cases
cat > apps/mobile/lib/application/chunking/providers/chunk_selection_provider.dart <<'EOF'
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../domain/value_objects/ayah_range.dart';

class ChunkSelectionState {
  final AyahRange? range;
  const ChunkSelectionState({required this.range});
  const ChunkSelectionState.initial() : range = null;

  ChunkSelectionState copyWith({AyahRange? range}) =>
      ChunkSelectionState(range: range ?? this.range);
}

class ChunkSelectionNotifier extends StateNotifier<ChunkSelectionState> {
  ChunkSelectionNotifier() : super(const ChunkSelectionState.initial());

  void clear() => state = const ChunkSelectionState.initial();

  void setRange(AyahRange range) {
    state = state.copyWith(range: range);
  }
}

final chunkSelectionProvider =
    StateNotifierProvider<ChunkSelectionNotifier, ChunkSelectionState>(
        (ref) => ChunkSelectionNotifier());
EOF

cat > apps/mobile/lib/application/chunking/use_cases/select_ayah_range.dart <<'EOF'
import '../../../domain/value_objects/ayah_range.dart';
import '../providers/chunk_selection_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SelectAyahRange {
  final StateNotifierProviderRef ref;
  SelectAyahRange(this.ref);

  void execute(int start, int end) {
    final range = AyahRange.create(start, end);
    ref.read(chunkSelectionProvider.notifier).setRange(range);
  }
}
EOF

cat > apps/mobile/lib/application/chunking/use_cases/create_chunk.dart <<'EOF'
import 'dart:math';
import '../../../domain/entities/chunk.dart';
import '../../../domain/failures/failure.dart';
import '../../../domain/repositories/chunk_repository.dart';
import '../../../domain/value_objects/either.dart';

class CreateChunk {
  final ChunkRepository _repository;
  CreateChunk(this._repository);

  Future<Either<Failure, Chunk>> execute({required int startVerse, required int endVerse}) async {
    if (endVerse < startVerse) {
      return Left(ValidationFailure('endVerse < startVerse'));
    }
    // Simple id generator (avoid external deps)
    final id = 'chunk-${DateTime.now().millisecondsSinceEpoch}-${Random().nextInt(1 << 32)}';
    final chunk = Chunk(id: id, startVerse: startVerse, endVerse: endVerse);
    final saved = await _repository.save(chunk);
    return saved.fold(
      (f) => Left(f),
      (_) => Right(chunk),
    );
  }
}
EOF

# 4) Application: PROGRESS provider + use cases
cat > apps/mobile/lib/application/progress/providers/progress_provider.dart <<'EOF'
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ProgressState {
  final int totalChunks;
  final int completedChunks;
  final DateTime? lastUpdated;

  const ProgressState({
    required this.totalChunks,
    required this.completedChunks,
    required this.lastUpdated,
  });

  const ProgressState.initial()
      : totalChunks = 0,
        completedChunks = 0,
        lastUpdated = null;

  double get completionRatio =>
      totalChunks == 0 ? 0.0 : (completedChunks / totalChunks).clamp(0, 1);

  ProgressState copyWith({int? totalChunks, int? completedChunks, DateTime? lastUpdated}) {
    return ProgressState(
      totalChunks: totalChunks ?? this.totalChunks,
      completedChunks: completedChunks ?? this.completedChunks,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }
}

class ProgressNotifier extends StateNotifier<ProgressState> {
  ProgressNotifier() : super(const ProgressState.initial());

  void setTotals({required int totalChunks, required int completedChunks}) {
    state = state.copyWith(
      totalChunks: totalChunks,
      completedChunks: completedChunks,
      lastUpdated: DateTime.now(),
    );
  }

  void incrementCompleted() {
    state = state.copyWith(
      completedChunks: state.completedChunks + 1,
      lastUpdated: DateTime.now(),
    );
  }
}

final progressProvider =
    StateNotifierProvider<ProgressNotifier, ProgressState>((ref) => ProgressNotifier());
EOF

cat > apps/mobile/lib/application/progress/use_cases/update_progress.dart <<'EOF'
import '../providers/progress_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class UpdateProgressTotals {
  final StateNotifierProviderRef ref;
  UpdateProgressTotals(this.ref);

  void execute({required int total, required int completed}) {
    ref.read(progressProvider.notifier).setTotals(
          totalChunks: total,
          completedChunks: completed,
        );
  }
}
EOF

# 5) Application: SYNC provider + use cases
cat > apps/mobile/lib/application/sync/providers/sync_provider.dart <<'EOF'
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SyncState {
  final bool isSyncing;
  final DateTime? lastSync;
  const SyncState({required this.isSyncing, required this.lastSync});

  const SyncState.initial() : isSyncing = false, lastSync = null;

  SyncState copyWith({bool? isSyncing, DateTime? lastSync}) =>
      SyncState(isSyncing: isSyncing ?? this.isSyncing, lastSync: lastSync ?? this.lastSync);
}

class SyncNotifier extends StateNotifier<SyncState> {
  SyncNotifier() : super(const SyncState.initial());

  Future<void> start() async {
    if (state.isSyncing) return;
    state = state.copyWith(isSyncing: true);
    // Simulated work
    await Future<void>.delayed(const Duration(milliseconds: 500));
    state = state.copyWith(isSyncing: false, lastSync: DateTime.now());
  }
}

final syncProvider =
    StateNotifierProvider<SyncNotifier, SyncState>((ref) => SyncNotifier());
EOF

cat > apps/mobile/lib/application/sync/use_cases/sync_now.dart <<'EOF'
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/sync_provider.dart';

class SyncNow {
  final StateNotifierProviderRef ref;
  SyncNow(this.ref);

  Future<void> execute() {
    return ref.read(syncProvider.notifier).start();
  }
}
EOF

echo "All use cases/providers and domain repository stubs have been written."
