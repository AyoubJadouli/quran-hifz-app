import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/recording.dart';
import '../providers/repository_providers.dart';

/// Exposes the list of recordings from the repository.
/// Call `ref.invalidate(recordingsListProvider)` after saving/deleting to refresh.
final recordingsListProvider = FutureProvider<List<Recording>>((ref) async {
  final repo = ref.read(recordingRepositoryProvider);
  final result = await repo.getAll();
  return result.fold(
    (failure) => <Recording>[],
    (list) => list,
  );
});
