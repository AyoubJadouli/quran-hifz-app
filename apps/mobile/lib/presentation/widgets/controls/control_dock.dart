import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../application/providers/quran_providers.dart';
import '../../../application/providers/session_providers.dart';
import '../../routes/app_router.dart';
import '../../../application/audio/providers/playback_provider.dart';
import '../../../application/providers/settings_providers.dart';
import '../../../application/providers/recording_state_provider.dart';

class ControlDock extends ConsumerWidget {
  const ControlDock({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goPrev = ref.read(goToPrevAyahProvider);
    final goNext = ref.read(goToNextAyahProvider);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 10,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Primary controls row (icon-only, center Record, RTL-aware order)
            LayoutBuilder(
              builder: (context, _) {
                // RTL-aware previous/next (icons only)
                final prevBtn = IconButton.filledTonal(
                  onPressed: goPrev,
                  tooltip: 'Previous ayah',
                  icon: const Icon(Icons.skip_next), // RTL: previous points right
                  iconSize: 28,
                );

                final nextBtn = IconButton.filledTonal(
                  onPressed: goNext,
                  tooltip: 'Next ayah',
                  icon: const Icon(Icons.skip_previous), // RTL: next points left
                  iconSize: 28,
                );

                // Central large actions
                final recordBtn = FloatingActionButton.large(
                  heroTag: 'home_record_fab',
                  onPressed: () {
                    Navigator.pushNamed(context, AppRoutes.recording);
                  },
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  foregroundColor: Colors.white,
                  child: const Icon(Icons.mic),
                );

                final last = ref.watch(lastRecordingPathProvider);
                final speed = ref.watch(playbackSpeedProvider);
                final playbackCtl = ref.read(playbackProvider.notifier);

                final playBtn = FloatingActionButton.large(
                  heroTag: 'home_play_fab',
                  onPressed: () async {
                    final path = last;
                    if (path == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('No recording selected')),
                      );
                      return;
                    }
                    await playbackCtl.start(path, speed: speed);
                    // TODO: auto-advance ayah visualization while playing
                  },
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  foregroundColor: Colors.white,
                  child: const Icon(Icons.play_arrow),
                );

                // Recitation (golden)
                final reciteBtn = FilledButton.icon(
                  onPressed: () {
                    ref.read(recitationModeProvider.notifier).state = true;
                  },
                  icon: const Icon(Icons.mic, color: Colors.black),
                  label: const Text('Recite', style: TextStyle(color: Colors.black)),
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.amber.shade600,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                    minimumSize: const Size(120, 48),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                );

                // Compact cyclic speed button
                final speedOptions = <double>[0.5, 0.75, 1.0, 1.25, 1.5, 2.0];
                final speedButton = SizedBox(
                  width: 48,
                  height: 48,
                  child: FilledButton.tonal(
                    onPressed: () {
                      final current = speed;
                      final idx = speedOptions.indexWhere((v) => v == current);
                      final nextIdx = (idx < 0 ? 0 : (idx + 1) % speedOptions.length);
                      ref.read(playbackSpeedProvider.notifier).state = speedOptions[nextIdx];
                    },
                    style: FilledButton.styleFrom(
                      padding: EdgeInsets.zero,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.fast_forward, size: 14),
                        const SizedBox(height: 2),
                        Text(
                          'x${speed.toStringAsFixed(speed % 1 == 0 ? 0 : 2)}',
                          style: const TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                );

                // Compact cyclic repetitions button
                final reps = ref.watch(ayahRepetitionsProvider);
                final repOptions = <int>[1, 2, 3, 4, 5];
                final repsButton = SizedBox(
                  width: 48,
                  height: 48,
                  child: FilledButton.tonal(
                    onPressed: () {
                      final idx = repOptions.indexOf(reps);
                      final nextIdx = (idx < 0 ? 0 : (idx + 1) % repOptions.length);
                      ref.read(ayahRepetitionsProvider.notifier).state = repOptions[nextIdx];
                    },
                    style: FilledButton.styleFrom(
                      padding: EdgeInsets.zero,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.loop, size: 14),
                        const SizedBox(height: 2),
                        Text(
                          '${reps}×',
                          style: const TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                );

                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Primary row: prev | [record, play] | next (RTL visual order)
                    Row(
                      textDirection: TextDirection.rtl,
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        prevBtn,
                        Row(
                          children: [
                            recordBtn,
                            const SizedBox(width: 16),
                            playBtn,
                          ],
                        ),
                        nextBtn,
                      ],
                    ),
                    const SizedBox(height: 8),
                    // Golden Recite button
                    Center(child: reciteBtn),
                    const SizedBox(height: 8),
                    // Compact selectors row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        speedButton,
                        const SizedBox(width: 12),
                        repsButton,
                      ],
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
