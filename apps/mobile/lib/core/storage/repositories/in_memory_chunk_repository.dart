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
