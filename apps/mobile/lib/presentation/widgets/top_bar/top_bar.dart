import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../application/providers/quran_providers.dart';
import 'surah_selector.dart';
import 'ayah_navigator.dart';
import 'navigation_buttons.dart';
import 'chunk_navigator.dart';
import '../../../application/providers/session_providers.dart';

class TopBar extends ConsumerWidget implements PreferredSizeWidget {
  const TopBar({super.key});

  // Make room for two lines
  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight * 2);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Row 2 data sources
    final currentAyah = ref.watch(currentAyahProvider);
    final surahAsync = ref.watch(selectedSurahProvider);
    final quranPct = ref.watch(percentProvider); // 0.0..1.0

    return AppBar(
      elevation: 0,
      titleSpacing: 0,
      centerTitle: true,
      toolbarHeight: 56,
      backgroundColor: Theme.of(context).colorScheme.surface,
      // ROW 1: Navigation
      title: LayoutBuilder(
        builder: (context, constraints) {
          final w = constraints.maxWidth;
          final compact = w <= 380;

          // First row layout: Chunk (left) | Surah (center) | Actions (right)
          return Row(
            children: [
              // LEFT: Chunk navigator
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: ChunkNavigator(),
                  ),
                ),
              ),
              // CENTER: Surah selector (explicitly centered)
              Expanded(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 260),
                    child: SurahSelector(),
                  ),
                ),
              ),
              // RIGHT: Actions (compact icons or full buttons)
              Expanded(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: compact
                        ? Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Arrows inverted for RTL feel (visual only)
                              IconButton(
                                icon: const Icon(Icons.chevron_right),
                                tooltip: 'Next',
                                onPressed: () {
                                  // TODO: next action
                                },
                                constraints: const BoxConstraints(
                                    minWidth: 36, minHeight: 36),
                                visualDensity: VisualDensity.compact,
                              ),
                              IconButton(
                                icon: const Icon(Icons.chevron_left),
                                tooltip: 'Previous',
                                onPressed: () {
                                  // TODO: previous action
                                },
                                constraints: const BoxConstraints(
                                    minWidth: 36, minHeight: 36),
                                visualDensity: VisualDensity.compact,
                              ),
                              PopupMenuButton<String>(
                                itemBuilder: (ctx) => const [
                                  PopupMenuItem(
                                      value: 'settings',
                                      child: Text('Settings')),
                                  PopupMenuItem(
                                      value: 'help', child: Text('Help')),
                                ],
                                icon: const Icon(Icons.more_vert),
                              ),
                            ],
                          )
                        : FittedBox(child: NavigationButtons()),
                  ),
                ),
              ),
            ],
          );
        },
      ),
      // ROW 2: Position & Stats moved to AppBar.bottom to avoid overlap and clipping
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(50),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final w = constraints.maxWidth;
            final ultraCompact = w <= 260; // only ayah + recite
            final veryCompact = w > 260 && w <= 340; // hide Surah chip
            final compact = w > 340 && w <= 420; // shorten labels

            return Container(
              height: 44,
              margin: const EdgeInsets.only(bottom: 4),
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceVariant,
                borderRadius: BorderRadius.circular(6),
              ),
              // Second row layout (AppBar.bottom):
              // LEFT: Surah % chip (percentage)
              // CENTER: Ayah navigator (centered)
              // RIGHT: Quran marker + stats
              child: Row(
                children: [
                  // LEFT: Surah percentage (scrollable and hide on ultra-compact)
                  if (!ultraCompact)
                    surahAsync.when(
                      data: (surah) {
                        final surahPct = (currentAyah /
                                surah.ayahCount.clamp(1, surah.ayahCount)) *
                            100.0;
                        final isComplete = currentAyah >= surah.ayahCount;
                        return SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _ProgressChip(
                                label: compact ? 'S' : 'Surah',
                                percentage: surahPct,
                                isComplete: isComplete,
                                icon: Icons.menu_book,
                              ),
                            ],
                          ),
                        );
                      },
                      loading: () => const SizedBox(
                        width: 60,
                        height: 12,
                        child: LinearProgressIndicator(minHeight: 2),
                      ),
                      error: (_, __) => const SizedBox.shrink(),
                    )
                  else
                    const SizedBox.shrink(),

                  // CENTER: Ayah navigator
                  Expanded(
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 220),
                        child: const AyahNavigator(),
                      ),
                    ),
                  ),

                  // RIGHT: stats only (removed Quran marker as requested)
                  if (!ultraCompact)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.bar_chart, size: 20),
                          tooltip: 'View statistics',
                          onPressed: () => _showStatsModal(context),
                          padding: EdgeInsets.zero,
                          constraints:
                              const BoxConstraints(minWidth: 36, minHeight: 36),
                        ),
                      ],
                    )
                  else
                    const SizedBox.shrink(),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
 
class _ProgressChip extends StatelessWidget {
  final String label;
  final double percentage; // 0..100
  final bool isComplete;
  final IconData icon;

  const _ProgressChip({
    required this.label,
    required this.percentage,
    required this.isComplete,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final color =
        isComplete ? Colors.green : Theme.of(context).colorScheme.primary;
    final pctText = isComplete
        ? '✓'
        : '${percentage.isFinite ? percentage.clamp(0, 100).toStringAsFixed(percentage < 1 ? 2 : 0) : '0'}%';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            '$label: ',
            style: TextStyle(
              fontSize: 11,
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
            ),
          ),
          Text(
            pctText,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
 
class _ProgressMarker extends StatelessWidget {
  final double percentage; // 0..1
  final double width;
  final IconData icon;

  const _ProgressMarker({
    super.key,
    required this.percentage,
    this.width = 80,
    this.icon = Icons.auto_stories,
  });

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          SizedBox(
            width: width,
            height: 6,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: LinearProgressIndicator(
                value: percentage.isFinite ? percentage.clamp(0.0, 1.0) : 0.0,
                backgroundColor: color.withOpacity(0.2),
                valueColor: AlwaysStoppedAnimation<Color>(color),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

void _showStatsModal(BuildContext context) {
  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Memorization Statistics'),
      content: const SizedBox(
        width: 380,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              dense: true,
              leading: Icon(Icons.menu_book),
              title: Text('Current Surah'),
              subtitle: Text('Progress, recordings, time spent...'),
            ),
            Divider(height: 16),
            ListTile(
              dense: true,
              leading: Icon(Icons.auto_stories),
              title: Text('Overall Quran Progress'),
              subtitle: Text('Ayat, surahs, juz, timeline'),
            ),
            Divider(height: 16),
            ListTile(
              dense: true,
              leading: Icon(Icons.access_time),
              title: Text('Session Stats'),
              subtitle: Text('Today, this week, streak'),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: const Text('Close'),
        ),
      ],
    ),
  );
}
