import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../domain/entities/recording.dart';
import '../../../application/providers/repository_providers.dart';
import '../../../application/providers/recordings_providers.dart';

class RecordingsPanel extends ConsumerStatefulWidget {
  const RecordingsPanel({super.key});

  @override
  ConsumerState<RecordingsPanel> createState() => _RecordingsPanelState();
}

class _RecordingsPanelState extends ConsumerState<RecordingsPanel> {
  bool _isExpanded = true;
  bool _isSelectionMode = false;
  final Set<String> _selectedIds = {};

  @override
  Widget build(BuildContext context) {
    // Wire to repository via provider
    final recordingsAsync = ref.watch(recordingsListProvider);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      height: _isExpanded ? null : 0,
      child: Column(
        children: [
          ListTile(
            title: const Text('My Recordings'),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_isSelectionMode) ...[
                  Text('${_selectedIds.length} Selected'),
                  IconButton(
                    icon: const Icon(Icons.cancel),
                    onPressed: _exitSelectionMode,
                  ),
                ],
                IconButton(
                  icon: Icon(_isExpanded ? Icons.expand_less : Icons.expand_more),
                  onPressed: _toggleExpanded,
                ),
              ],
            ),
          ),
          if (_isExpanded) ...[
            if (recordingsAsync.when(data: (r) => r.isEmpty, loading: () => false, error: (_,__) => false)) ...[
              Flexible(
                fit: FlexFit.loose,
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.mic_off, size: 64, color: Colors.grey),
                      SizedBox(height: 16),
                      Text('No recordings yet'),
                      Text('Tap record to create your first take'),
                    ],
                  ),
                ),
              ),
            ] else ...[
              Flexible(
                fit: FlexFit.loose,
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: recordingsAsync.when(data: (r) => r.length, loading: () => 0, error: (_,__) => 0),
                  itemBuilder: (context, index) {
                    final recording = recordingsAsync.when(data: (r) => r[index], loading: () => null, error: (_,__) => null);
                    if (recording == null) return const ListTile();
                    final isSelected = _selectedIds.contains(recording.id);
                    return ListTile(
                      leading: _isSelectionMode
                          ? Checkbox(
                              value: isSelected,
                              onChanged: (value) => _toggleSelection(recording.id, value ?? false),
                            )
                          : const Radio(value: false, onChanged: null),
                      title: Text(recording.name),
                      subtitle: Text('${recording.createdAt.toLocal().toString().split(' ')[0]} | ${recording.duration.inMinutes}:${(recording.duration.inSeconds % 60).toString().padLeft(2, '0')}'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (recording.isFavorite) const Icon(Icons.star, size: 16, color: Colors.amber),
                          if (recording.isSynced) const Icon(Icons.cloud_done, size: 16, color: Colors.green),
                          IconButton(
                            icon: const Icon(Icons.play_arrow),
                            onPressed: () => _playPreview(recording),
                          ),
                        ],
                      ),
                      selected: isSelected,
                      onTap: _isSelectionMode
                          ? () => _toggleSelection(recording.id, !isSelected)
                          : () => _selectRecording(recording),
                      onLongPress: () => _enterSelectionMode(),
                    );
                  },
                ),
              ),
              if (_isSelectionMode)
                Container(
                  padding: const EdgeInsets.all(16),
                  color: Theme.of(context).colorScheme.surfaceVariant,
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.cloud_upload),
                        onPressed: _selectedIds.isEmpty ? null : () => _uploadSelected(),
                        tooltip: 'Upload',
                      ),
                      IconButton(
                        icon: const Icon(Icons.download),
                        onPressed: _selectedIds.isEmpty ? null : () => _downloadSelected(),
                        tooltip: 'Download',
                      ),
                      IconButton(
                        icon: const Icon(Icons.share),
                        onPressed: _selectedIds.length == 1 ? () => _shareSelected() : null,
                        tooltip: 'Share',
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete),
                        onPressed: _selectedIds.isEmpty ? null : () => _deleteSelected(),
                        tooltip: 'Delete',
                      ),
                    ],
                  ),
                ),
            ],
          ],
        ],
      ),
    );
  }

  void _toggleExpanded() {
    setState(() {
      _isExpanded = !_isExpanded;
    });
  }

  void _enterSelectionMode() {
    setState(() {
      _isSelectionMode = true;
    });
  }

  void _exitSelectionMode() {
    setState(() {
      _isSelectionMode = false;
      _selectedIds.clear();
    });
  }

  void _toggleSelection(String id, bool isSelected) {
    setState(() {
      if (isSelected) {
        _selectedIds.add(id);
      } else {
        _selectedIds.remove(id);
      }
      if (_selectedIds.isEmpty) _exitSelectionMode();
    });
  }

  void _selectRecording(Recording recording) {
    // Set as active or play
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Selected ${recording.name} - TODO')),
    );
  }

  void _playPreview(Recording recording) {
    // Preview playback
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Playing preview ${recording.name} - TODO')),
    );
  }

  void _uploadSelected() {
    // Upload action
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Upload selected - TODO')),
    );
  }

  void _downloadSelected() {
    // Download action
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Download selected - TODO')),
    );
  }

  void _shareSelected() {
    // Share action
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Share selected - TODO')),
    );
  }

  void _deleteSelected() {
    // Delete action with confirmation
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Recordings'),
        content: Text('Delete ${_selectedIds.length} recording(s)?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              // Delete logic
              _exitSelectionMode();
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Deleted - TODO')),
              );
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
