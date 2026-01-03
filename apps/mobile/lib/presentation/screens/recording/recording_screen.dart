import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import '../../../application/audio/providers/playback_provider.dart';
import '../../../application/providers/recording_state_provider.dart';
import '../../../application/providers/repository_providers.dart';
import '../../../application/providers/audio_platform_provider.dart';
import '../../../domain/entities/recording.dart';
import '../../../domain/entities/recording_segment.dart';
import '../../../application/chunking/providers/chunk_selection_provider.dart';
import '../../routes/app_router.dart';
import '../../widgets/quran/ayah_pager.dart';

class RecordingScreen extends ConsumerStatefulWidget {
  const RecordingScreen({super.key});

  @override
  ConsumerState<RecordingScreen> createState() => _RecordingScreenState();
}

class _RecordingScreenState extends ConsumerState<RecordingScreen> {
  String? _currentPath;
  bool _isRecording = false;
  String? _error;
  final List<int> _visitedAyah = [];
  int? _currentAyahIndex;

  Future<String> _nextRecordingPath() async {
    final appDir = await getApplicationDocumentsDirectory();
    final recDir = Directory('${appDir.path}/recordings');
    if (!await recDir.exists()) {
      await recDir.create(recursive: true);
    }
    final ts = DateTime.now().millisecondsSinceEpoch;
    final path = '${recDir.path}/rec_$ts.m4a';
    return path;
  }

  Future<void> _start() async {
    try {
      final audio = ref.read(audioPlatformProvider);
      final path = await _nextRecordingPath();
      _visitedAyah.clear();
      await audio.startRecording(path);
      setState(() {
        _currentPath = path;
        _isRecording = true;
        _error = null;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Recording started: $path')),
        );
      }
    } catch (e) {
      setState(() {
        _error = e.toString();
      });
    }
  }

  Future<void> _stop() async {
    try {
      final audio = ref.read(audioPlatformProvider);
      await audio.stopRecording();

      // Persist basic metadata to repository (in-memory for now)
      final path = _currentPath;
      if (path != null) {
        final repo = ref.read(recordingRepositoryProvider);
        final selection = ref.read(chunkSelectionProvider).range;
        final segments = List<RecordingSegment>.generate(
          _visitedAyah.length,
          (i) => RecordingSegment(ayahIndex: _visitedAyah[i], order: i),
        );
        final r = Recording(
          id: 'rec-${DateTime.now().millisecondsSinceEpoch}',
          filePath: path,
          duration: Duration.zero, // TODO: compute actual duration (native)
          ayahRange: selection,
          segments: segments,
        );
        await repo.save(r);
        // Update shared state with last path
        ref.read(lastRecordingPathProvider.notifier).state = path;
      }

      setState(() {
        _isRecording = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Recording saved: ${_currentPath ?? ""}')),
        );
      }
    } catch (e) {
      setState(() {
        _error = e.toString();
      });
    }
  }

  void _onAyahChanged(int idx) {
    _currentAyahIndex = idx;
    if (_isRecording) {
      if (_visitedAyah.isEmpty || _visitedAyah.last != idx) {
        _visitedAyah.add(idx);
      }
    }
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Recording')),
      floatingActionButton: FloatingActionButton.small(
        onPressed: _isRecording ? _stop : _start,
        child: Icon(_isRecording ? Icons.stop : Icons.mic),
        tooltip: _isRecording ? 'Stop recording' : 'Start recording',
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            ListTile(
              leading: Icon(_isRecording ? Icons.mic : Icons.mic_none),
              title: Text(_isRecording ? 'Recording...' : 'Ready to record'),
              subtitle: Text(_currentPath ?? 'No file yet'),
            ),
            const SizedBox(height: 12),
            if (_error != null)
              Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            const SizedBox(height: 12),
            // Verse visualizer or prompt to select verses
            Builder(
              builder: (context) {
                final selection = ref.watch(chunkSelectionProvider).range;
                if (selection != null) {
                  return AyahPager(
                    range: selection,
                    onAyahChanged: _onAyahChanged,
                    height: 260,
                  );
                }
                return Align(
                  alignment: Alignment.centerLeft,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pushNamed(context, AppRoutes.chunkSelect);
                    },
                    icon: const Icon(Icons.book_outlined),
                    label: const Text('Select verses to link'),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
            // Playback controls (play last/current, pause, stop)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  tooltip: 'Play last recording',
                  onPressed: () async {
                    final last = ref.read(lastRecordingPathProvider);
                    final notifier = ref.read(playbackProvider.notifier);
                    if (last != null) {
                      await notifier.start(last);
                    } else if (_currentPath != null) {
                      await notifier.start(_currentPath!);
                    } else {
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('No recording to play')),
                        );
                      }
                    }
                  },
                  icon: const Icon(Icons.play_arrow),
                ),
                IconButton(
                  tooltip: 'Pause',
                  onPressed: () => ref.read(playbackProvider.notifier).pause(),
                  icon: const Icon(Icons.pause),
                ),
                IconButton(
                  tooltip: 'Stop',
                  onPressed: () => ref.read(playbackProvider.notifier).stop(),
                  icon: const Icon(Icons.stop),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Spacer(),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton.icon(
                  onPressed: _isRecording ? null : _start,
                  icon: const Icon(Icons.fiber_manual_record, color: Colors.red),
                  label: const Text('Start'),
                ),
                const SizedBox(width: 16),
                ElevatedButton.icon(
                  onPressed: _isRecording ? _stop : null,
                  icon: const Icon(Icons.stop),
                  label: const Text('Stop'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
