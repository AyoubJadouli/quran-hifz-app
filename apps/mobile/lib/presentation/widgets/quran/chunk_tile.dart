import 'package:flutter/material.dart';
import '../../../domain/entities/chunk.dart';

class ChunkTile extends StatelessWidget {
  final Chunk chunk;
  final VoidCallback? onTap;

  const ChunkTile({super.key, required this.chunk, this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.bookmark),
      title: Text('Chunk ${chunk.id}'),
      subtitle: Text('Verses: ${chunk.startAyah} - ${chunk.endAyah}'),
      onTap: onTap,
    );
  }
}
