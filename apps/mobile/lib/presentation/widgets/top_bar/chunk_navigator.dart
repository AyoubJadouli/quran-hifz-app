import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../application/providers/quran_providers.dart';
import '../../../application/providers/settings_providers.dart';
import '../../../application/providers/session_providers.dart';

/// Line-1 chunk controls: shows "Chunk: start–end", Next Chunk, and Start Recitation.
class ChunkNavigator extends ConsumerWidget {
  const ChunkNavigator({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final surahAsync = ref.watch(selectedSurahProvider);
    final (start, end) = ref.watch(chunkRangeProvider);
    final cfg = ref.watch(configProvider);
    final nextChunk = ref.read(goToNextChunkProvider);

    return surahAsync.when(
      data: (surah) {
        return LayoutBuilder(
          builder: (context, constraints) {
            final compact = constraints.maxWidth < 260;
            final titleText = compact
                ? '$start – $end'
                : 'Chunk: $start – $end  (${cfg.chunkSize}/chunk)';
            final isRtl = Directionality.of(context) == TextDirection.rtl;
            final int count = (end - start + 1);
            return Row(
              mainAxisSize: MainAxisSize.max,
              children: [
                if (compact) ...[
                  Tooltip(
                    message: 'Prev chunk << - $end $start',
                    child: OutlinedButton(
                      onPressed: nextChunk,
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.green, width: 2),
                        minimumSize: const Size(36, 36),
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        visualDensity: VisualDensity.compact,
                        foregroundColor: Colors.green,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.keyboard_double_arrow_left, size: 18),
                          const SizedBox(width: 4),
                          Text('<< - $end $start'),
                        ],
                      ),
                    ),
                  ),
                ] else ...[
                  OutlinedButton.icon(
                    icon: const Icon(Icons.keyboard_double_arrow_left, size: 18),
                    label: Text('<< - $end $start'),
                    style: OutlinedButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      minimumSize: const Size(0, 36),
                      side: const BorderSide(color: Colors.green, width: 2),
                      foregroundColor: Colors.green,
                    ),
                    onPressed: nextChunk,
                  ),
                ],
              ],
            );
          },
        );
      },
      loading: () => const SizedBox(
        width: 120,
        height: 16,
        child: LinearProgressIndicator(minHeight: 2),
      ),
      error: (_, __) => const Text('Chunk: –'),
    );
  }
}
