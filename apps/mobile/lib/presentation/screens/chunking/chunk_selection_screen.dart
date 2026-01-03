import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../application/chunking/providers/chunk_selection_provider.dart';
import '../../../application/chunking/providers/create_chunk_provider.dart';
import '../../../application/chunking/use_cases/select_ayah_range.dart';

class ChunkSelectionScreen extends ConsumerStatefulWidget {
  const ChunkSelectionScreen({super.key});

  @override
  ConsumerState<ChunkSelectionScreen> createState() => _ChunkSelectionScreenState();
}

class _ChunkSelectionScreenState extends ConsumerState<ChunkSelectionScreen> {
  late final SelectAyahRange _selectRange;
  final _startCtrl = TextEditingController(text: '1');
  final _endCtrl = TextEditingController(text: '7');
  String? _error;

  @override
  void initState() {
    super.initState();
    _selectRange = SelectAyahRange(ref);
  }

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
                      _selectRange.execute(start, end);
                      setState(() {
                        _error = null;
                      });
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Range validated')),
                      );
                    } catch (e) {
                      setState(() {
                        _error = 'Invalid input: $e';
                      });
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
                      final result = await create.execute(startAyah: start, endAyah: end);
                      result.fold(
                        (f) => ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Error: $f')),
                        ),
                        (chunk) => ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Created chunk ${chunk.id} (${chunk.startAyah}-${chunk.endAyah})')),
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
