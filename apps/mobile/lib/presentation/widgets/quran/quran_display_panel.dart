import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../application/providers/quran_providers.dart';
import '../../../application/providers/session_providers.dart';
import '../../../application/audio/providers/playback_ayah_provider.dart';
import '../../../application/providers/repository_providers.dart';

import '../../../domain/entities/ayah.dart';

import 'arabic_verse.dart';
import 'transliteration.dart';
import 'translation.dart';

/// QuranDisplayPanel
/// Re-implemented with a simple, default PageView paging:
/// - Left-to-right swipe goes to NEXT ayah (reverse: true on PageView)
/// - Built-in page animation (no custom AnimatedSwitcher)
/// - Auto-advances during playback via PageController.animateToPage
class QuranDisplayPanel extends ConsumerStatefulWidget {
  const QuranDisplayPanel({super.key});

  @override
  ConsumerState<QuranDisplayPanel> createState() => _QuranDisplayPanelState();
}

class _QuranDisplayPanelState extends ConsumerState<QuranDisplayPanel> {
  PageController? _controller;
  List<Ayah> _ayahs = const [];
  bool _loading = true;
  int _currentPage = 0; // 0-based (ayahNumber - 1)

  @override
  void initState() {
    super.initState();

    // Load initial surah ayahs once we have a frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _loadAyahsForCurrentSurah();
    });
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _loadAyahsForCurrentSurah() async {
    if (!mounted) return;
    setState(() {
      _loading = true;
      _ayahs = const [];
    });

    final surah = ref.read(selectedSurahProvider).value;
    if (surah == null) {
      setState(() {
        _loading = false;
      });
      return;
    }

    // Capture currentAyah before awaiting to avoid reading providers after disposal
    final currAyahNum = ref.read(currentAyahProvider);

    final repo = ref.read(quranRepositoryProvider);
    final res = await repo.getAyahsForSurah(surah.number);
    if (!mounted) return;
    res.match(
      (failure) {
        if (!mounted) return;
        setState(() {
          _loading = false;
          _ayahs = const [];
        });
      },
      (list) {
        if (!mounted) return;
        final initial = (currAyahNum - 1).clamp(0, list.isNotEmpty ? list.length - 1 : 0);
        _controller?.dispose();
        _controller = PageController(initialPage: initial);
        setState(() {
          _ayahs = list;
          _currentPage = initial;
          _loading = false;
        });
      },
    );
  }

  void _animateToAyah(int ayahInSurah) {
    if (_controller == null || !_controller!.hasClients || _ayahs.isEmpty) return;
    final target = (ayahInSurah - 1).clamp(0, _ayahs.length - 1);
    final curr = (_controller!.page ?? _currentPage.toDouble()).round();

    // With reverse: true, smaller index visually moves to the RIGHT (we treat that as NEXT)
    int dir;
    if (target < curr) {
      dir = 1; // NEXT (left-to-right)
    } else if (target > curr) {
      dir = -1; // PREV (right-to-left)
    } else {
      dir = 0;
    }
    if (dir != 0) {
      ref.read(navDirectionProvider.notifier).state = dir;
    }

    _controller!.animateToPage(
      target,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    // Move ref.listen into build (Riverpod constraint for this version)
    ref.listen(selectedSurahProvider, (prev, next) {
      if (next.hasValue) {
        _loadAyahsForCurrentSurah();
      }
    });
    ref.listen<AsyncValue<PlaybackAyahEvent?>>(playbackAyahEventsProvider, (prev, next) {
      final ev = next.valueOrNull;
      if (ev == null) return;
      _animateToAyah(ev.ayahInSurah);
    });

    final recite = ref.watch(recitationModeProvider);

    if (_loading) {
      return const Expanded(
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (_ayahs.isEmpty) {
      return const Expanded(
        child: Center(child: Text('No ayah selected')),
      );
    }

    // Use built-in page swipe animation.
    // reverse: true means swiping RIGHT (left-to-right) advances to higher ayah number (NEXT).
    final pageView = PageView.builder(
      reverse: true,
      controller: _controller,
      itemCount: _ayahs.length,
      onPageChanged: (i) {
        // Determine direction under reverse:true semantics
        int dir;
        if (i < _currentPage) {
          dir = 1; // NEXT (left-to-right swipe)
        } else if (i > _currentPage) {
          dir = -1; // PREV (right-to-left swipe)
        } else {
          dir = 0;
        }
        if (dir != 0) {
          ref.read(navDirectionProvider.notifier).state = dir;
        }

        _currentPage = i;
        final ayahNum = i + 1;
        ref.read(currentAyahProvider.notifier).state = ayahNum;
        // Force recompute for any dependent UI
        ref.invalidate(currentAyahsProvider);
      },
      itemBuilder: (context, index) {
        final ayah = _ayahs[index];
        return SingleChildScrollView(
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
                  Transliterations(ayah: ayah),
                  const SizedBox(height: 16),
                  Translation(ayah: ayah),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
        );
      },
    );

    return Expanded(
      child: Stack(
        children: [
          // Disable touch interaction in recitation mode (but keep showing last content)
          AbsorbPointer(
            absorbing: recite,
            child: pageView,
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
                      child: _RecitationOverlay(onNextChunk: () {
                        final goNextChunk = ref.read(goToNextChunkProvider);
                        goNextChunk();
                        ref.read(recitationModeProvider.notifier).state = true;
                      }, onContinue: () {
                        ref.read(recitationModeProvider.notifier).state = false;
                      }),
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

class _RecitationOverlay extends StatelessWidget {
  final VoidCallback onNextChunk;
  final VoidCallback onContinue;
  const _RecitationOverlay({required this.onNextChunk, required this.onContinue});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text(
          'Recitation Mode',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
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
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Revision playback (TODO)')),
                );
              },
            ),
            FilledButton(
              onPressed: onContinue,
              child: const Text('Continue'),
            ),
            OutlinedButton(
              onPressed: onNextChunk,
              child: const Text('Next Chunk'),
            ),
          ],
        ),
      ],
    );
  }
}
