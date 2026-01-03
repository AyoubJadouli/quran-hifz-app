import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../application/chunking/providers/chunk_list_provider.dart';
import '../../widgets/quran/chunk_tile.dart';

class ChunkListScreen extends ConsumerWidget {
  const ChunkListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chunksAsync = ref.watch(chunkListProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Chunks')),
      body: chunksAsync.when(
        data: (chunks) {
          if (chunks.isEmpty) {
            return const Center(child: Text('No chunks yet'));
          }
          return ListView.separated(
            itemCount: chunks.length,
            itemBuilder: (ctx, i) => ChunkTile(chunk: chunks[i]),
            separatorBuilder: (_, __) => const Divider(height: 1),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }
}
