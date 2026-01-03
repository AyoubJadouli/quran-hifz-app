import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../use_cases/create_chunk.dart';
import '../../providers/repository_providers.dart';

final createChunkUseCaseProvider = Provider<CreateChunk>((ref) {
  final repo = ref.read(chunkRepositoryProvider);
  return CreateChunk(repo);
});
