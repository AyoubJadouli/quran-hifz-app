import '../entities/recording.dart';
import '../failures/failure.dart';
import '../value_objects/either.dart';

abstract class RecordingRepository {
  Future<Either<Failure, Recording>> getById(String id);
  Future<Either<Failure, List<Recording>>> getAll();
  Future<Either<Failure, void>> save(Recording recording);
}
