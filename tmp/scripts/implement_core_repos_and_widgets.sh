#!/usr/bin/env bash
set -euo pipefail

echo "Implementing core repositories (in-memory) and common widgets + repository providers..."

# Ensure dirs
mkdir -p apps/mobile/lib/core/storage/repositories
mkdir -p apps/mobile/lib/application/providers
mkdir -p apps/mobile/lib/presentation/widgets/{common,quran}

# In-memory RecordingRepository implementation (Core layer: Infrastructure)
cat > apps/mobile/lib/core/storage/repositories/in_memory_recording_repository.dart <<'EOF'
import 'dart:collection';
import '../../../domain/repositories/recording_repository.dart';
import '../../../domain/entities/recording.dart';
import '../../../domain/value_objects/either.dart';
import '../../../domain/failures/failure.dart';

class InMemoryRecordingRepository implements RecordingRepository {
  final Map<String, Recording> _store = HashMap();

  @override
  Future<Either<Failure, Recording>> getById(String id) async {
    final r = _store[id];
    if (r == null) {
      return Left(NotFoundFailure('Recording $id not found'));
    }
    return Right(r);
  }

  @override
  Future<Either<Failure, List<Recording>>> getAll() async {
    return Right(_store.values.toList(growable: false));
  }

  @override
  Future<Either<Failure, void>> save(Recording recording) async {
    _store[recording.id] = recording;
    return const Right(null);
  }
}
EOF

# In-memory ChunkRepository implementation (Core layer: Infrastructure)
cat > apps/mobile/lib/core/storage/repositories/in_memory_chunk_repository.dart <<'EOF'
import 'dart:collection';
import '../../../domain/repositories/chunk_repository.dart';
import '../../../domain/entities/chunk.dart';
import '../../../domain/value_objects/either.dart';
import '../../../domain/failures/failure.dart';

class InMemoryChunkRepository implements ChunkRepository {
  final Map<String, Chunk> _store = HashMap();

  @override
  Future<Either<Failure, Chunk>> getById(String id) async {
    final c = _store[id];
    if (c == null) {
      return Left(NotFoundFailure('Chunk $id not found'));
    }
    return Right(c);
  }

  @override
  Future<Either<Failure, List<Chunk>>> getAll() async {
    return Right(_store.values.toList(growable: false));
  }

  @override
  Future<Either<Failure, void>> save(Chunk chunk) async {
    _store[chunk.id] = chunk;
    return const Right(null);
  }

  @override
  Future<Either<Failure, void>> delete(String id) async {
    if (!_store.containsKey(id)) {
      return Left(NotFoundFailure('Chunk $id not found'));
    }
    _store.remove(id);
    return const Right(null);
  }
}
EOF

# Providers to expose repositories via Riverpod (Application layer dependency injection)
cat > apps/mobile/lib/application/providers/repository_providers.dart <<'EOF'
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/repositories/recording_repository.dart';
import '../../domain/repositories/chunk_repository.dart';
import '../../core/storage/repositories/in_memory_recording_repository.dart';
import '../../core/storage/repositories/in_memory_chunk_repository.dart';

final recordingRepositoryProvider = Provider<RecordingRepository>(
  (ref) => InMemoryRecordingRepository(),
);

final chunkRepositoryProvider = Provider<ChunkRepository>(
  (ref) => InMemoryChunkRepository(),
);
EOF

# Common widgets: LoadingIndicator and ErrorDisplay (Presentation layer)
cat > apps/mobile/lib/presentation/widgets/common/loading_indicator.dart <<'EOF'
import 'package:flutter/material.dart';

class LoadingIndicator extends StatelessWidget {
  final String? label;
  const LoadingIndicator({super.key, this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const CircularProgressIndicator(),
        if (label != null) ...[
          const SizedBox(height: 12),
          Text(label!, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ],
    );
  }
}
EOF

cat > apps/mobile/lib/presentation/widgets/common/error_display.dart <<'EOF'
import 'package:flutter/material.dart';

class ErrorDisplay extends StatelessWidget {
  final Object error;
  final VoidCallback? onRetry;
  const ErrorDisplay({super.key, required this.error, this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.error_outline, color: Theme.of(context).colorScheme.error, size: 32),
        const SizedBox(height: 8),
        Text('$error', textAlign: TextAlign.center),
        if (onRetry != null) ...[
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: const Text('Retry'),
          ),
        ],
      ],
    );
  }
}
EOF

# Quran widget: AyahTile (Presentation layer)
cat > apps/mobile/lib/presentation/widgets/quran/ayah_tile.dart <<'EOF'
import 'package:flutter/material.dart';

class AyahTile extends StatelessWidget {
  final int surah;
  final int ayah;
  final String text;
  final VoidCallback? onTap;

  const AyahTile({
    super.key,
    required this.surah,
    required this.ayah,
    required this.text,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(
        text,
        textDirection: TextDirection.rtl,
        style: const TextStyle(fontSize: 18),
      ),
      subtitle: Text('Surah $surah • Ayah $ayah'),
      onTap: onTap,
    );
  }
}
EOF

echo "Core repositories and common widgets implemented."
