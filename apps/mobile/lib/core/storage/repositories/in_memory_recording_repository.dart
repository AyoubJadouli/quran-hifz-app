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
