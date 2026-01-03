import 'dart:math';
import '../../../domain/entities/chunk.dart';
import '../../../domain/failures/failure.dart';
import '../../../domain/repositories/chunk_repository.dart';
import '../../../domain/value_objects/either.dart';

class CreateChunk {
  final ChunkRepository _repository;
  CreateChunk(this._repository);

  Future<Either<Failure, Chunk>> execute({required int startAyah, required int endAyah, int surahNumber = 1}) async {
    if (endAyah < startAyah) {
      return Left(ValidationFailure('endAyah < startAyah'));
    }
    // Simple id generator (avoid external deps)
    final id = 'chunk-${DateTime.now().millisecondsSinceEpoch}-${Random().nextInt(1 << 32)}';
    final chunk = Chunk(
      id: id,
      surahNumber: surahNumber,
      startAyah: startAyah,
      endAyah: endAyah,
      ayat: const [],
    );
    final saved = await _repository.save(chunk);
    return saved.fold(
      (f) => Left(f),
      (_) => Right(chunk),
    );
  }
}
