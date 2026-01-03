import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../application/providers/repository_providers.dart';
import '../../../domain/value_objects/ayah_range.dart';
import 'package:quran_data/src/models/quran_ayah.dart';

/// AyahPager
/// - Shows one ayah per "slide"
/// - Left/Right arrows to browse within the provided range
/// - Calls onAyahChanged with the globalIndex whenever the visible slide changes
class AyahPager extends ConsumerStatefulWidget {
  final AyahRange range;
  final ValueChanged<int>? onAyahChanged; // globalIndex
  final double height;

  const AyahPager({
    super.key,
    required this.range,
    this.onAyahChanged,
    this.height = 220,
  });

  @override
  ConsumerState<AyahPager> createState() => _AyahPagerState();
}

class _AyahPagerState extends ConsumerState<AyahPager> {
  final PageController _controller = PageController();
  int _page = 0;
  List<QuranAyah> _ayat = const [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadAyat();
  }

  Future<void> _loadAyat() async {
    setState(() {
      _loading = true;
    });
    final repo = ref.read(quranRepositoryProvider);
    final futures = <Future<QuranAyah?>>[];
    for (int i = widget.range.start; i <= widget.range.end; i++) {
      futures.add(repo.getAyahByGlobalIndex(i));
    }
    final results = await Future.wait(futures);
    final ayat = results.whereType<QuranAyah>().toList(growable: false);
    setState(() {
      _ayat = ayat;
      _loading = false;
    });
    if (ayat.isNotEmpty && widget.onAyahChanged != null) {
      widget.onAyahChanged!(ayat.first.globalIndex);
    }
  }

  void _prev() {
    if (_page > 0) {
      _controller.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _next() {
    if (_page + 1 < _ayat.length) {
      _controller.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return SizedBox(
        height: widget.height,
        child: const Center(child: CircularProgressIndicator()),
      );
    }
    if (_ayat.isEmpty) {
      return SizedBox(
        height: widget.height,
        child: const Center(child: Text('No verses available')),
      );
    }

    final currentAyah = _ayat[_page];
    final total = _ayat.length;
    final counterText = '${_page + 1} / $total';

    return Container(
      height: widget.height,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.25),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Column(
        children: [
          // Top nav - Hardcoded RTL order: left=next, right=previous
          Row(
            children: [
              // Left button: Next ayah (forward arrow pointing right)
              IconButton(
                onPressed: _next,
                icon: const Icon(Icons.arrow_forward),
                tooltip: 'Next ayah',
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'سورة ${currentAyah.surah} • آية ${currentAyah.ayahInSurah == 0 ? currentAyah.globalIndex : currentAyah.ayahInSurah}',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              const SizedBox(width: 8),
              Text(counterText, style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(width: 8),
              // Right button: Previous ayah (back arrow pointing left)
              IconButton(
                onPressed: _prev,
                icon: const Icon(Icons.arrow_back),
                tooltip: 'Previous ayah',
              ),
            ],
          ),
          const SizedBox(height: 8),
          // PageView with built-in slide animation (next slides from right for RTL feel)
          Expanded(
            child: PageView.builder(
              // Standard LTR paging, but slide animation matches RTL: next from right-to-left
              controller: _controller,
              onPageChanged: (i) {
                setState(() => _page = i);
                if (widget.onAyahChanged != null) {
                  widget.onAyahChanged!(_ayat[i].globalIndex);
                }
              },
              itemCount: _ayat.length,
              itemBuilder: (context, index) {
                final a = _ayat[index];
                return Align(
                  key: ValueKey(a.globalIndex),
                  alignment: Alignment.topRight,
                  child: LayoutBuilder(
                    builder: (ctx, cons) {
                      // Adaptive font size for small phone screens
                      final base =
                          Theme.of(context).textTheme.headlineSmall?.fontSize ?? 24.0;
                      // Scale roughly with width; clamp to keep readable and avoid overflow
                      final fs = (cons.maxWidth / 18).clamp(16.0, base);
                      return SingleChildScrollView(
                        child: Text(
                          a.arabicText,
                          textAlign: TextAlign.start,
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                height: 1.6,
                                fontSize: fs,
                              ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
