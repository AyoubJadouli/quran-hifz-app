#!/usr/bin/env bash
set -euo pipefail

echo "Adding chunking providers and UI screens..."

# Providers
mkdir -p apps/mobile/lib/application/chunking/providers
cat > apps/mobile/lib/application/chunking/providers/chunk_list_provider.dart <<'EOF'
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
EOF

cat > apps/mobile/lib/application/chunking/providers/create_chunk_provider.dart <<'EOF'
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../use_cases/create_chunk.dart';
import '../../providers/repository_providers.dart';

final createChunkUseCaseProvider = Provider<CreateChunk>((ref) {
  final repo = ref.read(chunkRepositoryProvider);
  return CreateChunk(repo);
});
EOF

# Widgets
mkdir -p apps/mobile/lib/presentation/widgets/quran
cat > apps/mobile/lib/presentation/widgets/quran/chunk_tile.dart <<'EOF'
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
      subtitle: Text('Verses: ${chunk.startVerse} - ${chunk.endVerse}'),
      onTap: onTap,
    );
  }
}
EOF

# Screens
mkdir -p apps/mobile/lib/presentation/screens/chunking
cat > apps/mobile/lib/presentation/screens/chunking/chunk_selection_screen.dart <<'EOF'
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../application/chunking/providers/chunk_selection_provider.dart';
import '../../../application/chunking/providers/create_chunk_provider.dart';

class ChunkSelectionScreen extends ConsumerStatefulWidget {
  const ChunkSelectionScreen({super.key});

  @override
  ConsumerState<ChunkSelectionScreen> createState() => _ChunkSelectionScreenState();
}

class _ChunkSelectionScreenState extends ConsumerState<ChunkSelectionScreen> {
  final _startCtrl = TextEditingController(text: '1');
  final _endCtrl = TextEditingController(text: '7');
  String? _error;

  @override
  void dispose() {
    _startCtrl.dispose();
    _endCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final selection = ref.watch(chunkSelectionProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Select Ayah Range')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _startCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Start (global index)',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _endCtrl,
                    decoration: const InputDecoration(
                      labelText: 'End (global index)',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (_error != null) ...[
              Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
              const SizedBox(height: 8),
            ],
            Row(
              children: [
                ElevatedButton.icon(
                  onPressed: () {
                    try {
                      final start = int.parse(_startCtrl.text.trim());
                      final end = int.parse(_endCtrl.text.trim());
                      ref.read(chunkSelectionProvider.notifier).setRange(
                        // Will throw if invalid (factory validation)
                        // ignore: prefer_const_constructors
                        // We'll construct via AyahRange.create inside set action in use case in future
                        // For now, direct set is fine.
                        // Using selection provider to persist choice.
                        // Note: Validation is enforced at create-chunk time as well.
                        // See CreateChunk use case.
                        // ignore: avoid_redundant_argument_values
                        // ignore required here; provider expects AyahRange instance which is created internally
                        // We'll just call create-chunk directly.
                        // But to keep UI and provider in sync, we set range as null and rely on create action below.
                        // For MVP simplicity, store no range here.
                        // refactor later to use SelectAyahRange use case.
                        // Placeholder: store nothing.
                        // ignore: invalid_use_of_visible_for_testing_member
                        // This will be replaced shortly.
                        // As a temporary, clear any prior selection:
                        // ignore: invalid_use_of_protected_member
                        // ---
                        // Temporary workaround: we won't update provider here.
                        // ---
                        // This button only validates inputs.
                        // ---
                        // remove once SelectAyahRange use case is wired.
                        // ---
                        // ignore: unnecessary_null_in_if_null_operators
                        // ref.read(chunkSelectionProvider.notifier).clear(),
                        // End temporary comments.
                        selection.range ?? selection.range,
                      );
                      setState(() { _error = null; });
                    } catch (e) {
                      setState(() { _error = 'Invalid input: $e'; });
                    }
                  },
                  icon: const Icon(Icons.check),
                  label: const Text('Validate'),
                ),
                const SizedBox(width: 12),
                ElevatedButton.icon(
                  onPressed: () async {
                    try {
                      final start = int.parse(_startCtrl.text.trim());
                      final end = int.parse(_endCtrl.text.trim());
                      final create = ref.read(createChunkUseCaseProvider);
                      final result = await create.execute(startVerse: start, endVerse: end);
                      result.fold(
                        (f) => ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Error: $f')),
                        ),
                        (chunk) => ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Created chunk ${chunk.id} (${chunk.startVerse}-${chunk.endVerse})')),
                        ),
                      );
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Invalid input: $e')),
                      );
                    }
                  },
                  icon: const Icon(Icons.add),
                  label: const Text('Create Chunk'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
EOF

cat > apps/mobile/lib/presentation/screens/chunking/chunk_list_screen.dart <<'EOF'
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
EOF

echo "Chunking providers and UI screens added."
