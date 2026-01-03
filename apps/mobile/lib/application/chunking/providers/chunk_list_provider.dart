import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../domain/entities/chunk.dart';
import '../../providers/repository_providers.dart';

final chunkListProvider = FutureProvider<List<Chunk>>((ref) async {
  final repo = ref.read(chunkRepositoryProvider);
  final result = await repo.getAll();
  return result.fold(
    (f) => throw Exception(f.toString()),
    (list) => list,
  );
});
