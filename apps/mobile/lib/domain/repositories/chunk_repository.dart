import '../entities/chunk.dart';
import '../failures/failure.dart';
import '../value_objects/either.dart';

abstract class ChunkRepository {
  Future<Either<Failure, Chunk>> getById(String id);
  Future<Either<Failure, List<Chunk>>> getAll();
  Future<Either<Failure, void>> save(Chunk chunk);
  Future<Either<Failure, void>> delete(String id);
}
