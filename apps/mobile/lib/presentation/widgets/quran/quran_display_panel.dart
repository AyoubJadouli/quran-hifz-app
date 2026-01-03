import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../application/providers/quran_providers.dart';
import '../../../application/providers/session_providers.dart';
import 'arabic_verse.dart';
import 'transliteration.dart';
import 'translation.dart';

class QuranDisplayPanel extends ConsumerWidget {
  const QuranDisplayPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ayahsAsync = ref.watch(currentAyahsProvider);
    final recite = ref.watch(recitationModeProvider);
    final dir = ref.watch(navDirectionProvider); // -1 back, 1 forward
    final goNext = ref.read(goToNextAyahProvider);
    final goPrev = ref.read(goToPrevAyahProvider);
    final goNextChunk = ref.read(goToNextChunkProvider);
    final isRTL = Directionality.of(context) == TextDirection.rtl;

    return Expanded(
      child: Stack(
        children: [
          ayahsAsync.when(
            data: (ayahs) {
              if (ayahs.isEmpty) {
                return const Center(child: Text('No ayah selected'));
              }
              // For now, show first ayah; extend for chunk
              final ayah = ayahs.first;
              return GestureDetector(
                onDoubleTap: () {
                  if (recite) return;
                  goNext();
                },
                onHorizontalDragEnd: (details) {
                  if (recite) return;
                  final v = details.primaryVelocity ?? 0;
                  if (isRTL) {
                    // RTL: swipe right (positive velocity) -> next, left (negative) -> prev
                    if (v > 150) {
                      goNext();
                    } else if (v < -150) {
                      goPrev();
                    }
                  } else {
                    // LTR (fallback): left -> next, right -> prev
                    if (v < -150) {
                      goNext();
                    } else if (v > 150) {
                      goPrev();
                    }
                  }
                },
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 400),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  transitionBuilder: (child, animation) {
                    // Determine incoming vs outgoing child using the current key
                    final currentKey =
                        ValueKey('ayah-${ayah.surahNumber}-${ayah.ayahNumber}');
                    final isIncoming = child.key == currentKey;

                    // Navigation direction (default forward if 0)
                    final effectiveDir = (dir == 0) ? 1 : dir;

                    // Adapt slide direction for RTL
                    final inFrom = isRTL
                        ? Offset(effectiveDir > 0 ? 1.0 : -1.0, 0.0)   // RTL: next enters from right
                        : Offset(effectiveDir > 0 ? -1.0 : 1.0, 0.0);  // LTR: next enters from left

                    final outTo = isRTL
                        ? Offset(effectiveDir > 0 ? -1.0 : 1.0, 0.0)   // RTL: current exits to left on next
                        : Offset(effectiveDir > 0 ? 1.0 : -1.0, 0.0);  // LTR: current exits to right on next

                    final inTween = Tween<Offset>(begin: inFrom, end: Offset.zero)
                        .chain(CurveTween(curve: Curves.easeOutCubic));
                    final outTween = Tween<Offset>(begin: Offset.zero, end: outTo)
                        .chain(CurveTween(curve: Curves.easeInCubic));

                    return ClipRect(
                      child: SlideTransition(
                        position:
                            isIncoming ? animation.drive(inTween) : animation.drive(outTween),
                        child: child,
                      ),
                    );
                  },
                  child: SingleChildScrollView(
                    key: ValueKey('ayah-${ayah.surahNumber}-${ayah.ayahNumber}'),
                    padding: EdgeInsets.fromLTRB(
                      16,
                      28,
                      16,
                      MediaQuery.of(context).padding.bottom + 140,
                    ),
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 800),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const SizedBox(height: 8),
                            ArabicVerse(ayah: ayah),
                            const SizedBox(height: 16),
                            Transliterations(ayah: ayah), // Optional, toggle later
                            const SizedBox(height: 16),
                            Translation(ayah: ayah),
                            const SizedBox(height: 8),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stack) =>
                Center(child: Text('Error loading ayah: $error')),
          ),
          if (recite)
            Positioned.fill(
              child: Container(
                color: Colors.black.withOpacity(0.55),
                child: Center(
                  child: Card(
                    elevation: 8,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            'Recitation Mode',
                            style: TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Ayat hidden. Recite the current chunk from memory.',
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          Wrap(
                            spacing: 8,
                            children: [
                              OutlinedButton.icon(
                                icon: const Icon(Icons.play_arrow),
                                label: const Text('Revision'),
                                onPressed: () {
                                  // TODO: trigger preview playback of active recording
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Revision playback (TODO)'),
                                    ),
                                  );
                                },
                              ),
                              FilledButton(
                                onPressed: () {
                                  // Exit recitation mode, reveal ayat
                                  ref
                                      .read(recitationModeProvider.notifier)
                                      .state = false;
                                },
                                child: const Text('Continue'),
                              ),
                              OutlinedButton(
                                onPressed: () {
                                  goNextChunk();
                                  // keep recitation mode for next chunk
                                  ref
                                      .read(recitationModeProvider.notifier)
                                      .state = true;
                                },
                                child: const Text('Next Chunk'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
