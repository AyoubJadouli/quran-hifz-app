import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../widgets/audio/playback_controls.dart';
import '../../../application/audio/providers/playback_provider.dart';
import '../../../application/providers/recording_state_provider.dart';

class PlaybackScreen extends ConsumerStatefulWidget {
  const PlaybackScreen({super.key});

  @override
  ConsumerState<PlaybackScreen> createState() => _PlaybackScreenState();
}

class _PlaybackScreenState extends ConsumerState<PlaybackScreen> {
  double _speed = 1.0;

  Future<void> _play() async {
    final last = ref.read(lastRecordingPathProvider);
    final path = last ?? '/path/to/sample.m4a';
    // Ensure auto-slide can resolve the active recording being played
    ref.read(lastRecordingPathProvider.notifier).state = path;
    await ref.read(playbackProvider.notifier).start(path, speed: _speed);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(playbackProvider);
    final last = ref.watch(lastRecordingPathProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Playback')),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text('Position: ${state.position.inSeconds}s'),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                const Text('Speed'),
                Expanded(
                  child: Slider(
                    min: 0.5,
                    max: 2.0,
                    divisions: 15,
                    label: '${_speed.toStringAsFixed(2)}x',
                    value: _speed,
                    onChanged: (v) => setState(() => _speed = v),
                  ),
                ),
                Text('${_speed.toStringAsFixed(2)}x'),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              last != null ? 'Last recording: $last' : 'No recording captured yet',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: PlaybackControls(
              onPlay: _play,
              onPause: () => ref.read(playbackProvider.notifier).pause(),
              onResume: () => ref.read(playbackProvider.notifier).resume(),
              onStop: () => ref.read(playbackProvider.notifier).stop(),
            ),
          ),
        ],
      ),
    );
  }
}
