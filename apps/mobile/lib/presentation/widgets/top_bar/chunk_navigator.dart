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
            return Row(
              mainAxisSize: MainAxisSize.max,
              children: [
                Flexible(
                  child: Text(
                    titleText,
                    style: Theme.of(context).textTheme.bodyMedium,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                if (compact) ...[
                  IconButton(
                    icon: Icon(isRtl ? Icons.skip_previous : Icons.skip_next, size: 20),
                    tooltip: 'Next chunk',
                    onPressed: nextChunk,
                    visualDensity: VisualDensity.compact,
                    constraints:
                        const BoxConstraints(minWidth: 36, minHeight: 36),
                  ),
                ] else ...[
                  OutlinedButton.icon(
                    icon: Icon(isRtl ? Icons.skip_previous : Icons.skip_next, size: 18),
                    label: const Text('Next Chunk'),
                    style: OutlinedButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      padding:
                          const EdgeInsets.symmetric(horizontal: 10),
                      minimumSize: const Size(0, 36),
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
