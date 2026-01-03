import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../application/providers/repository_providers.dart';
import '../../../domain/value_objects/ayah_range.dart';
import 'package:quran_data/src/models/quran_ayah.dart';

/// Visualizes the selected ayah range by showing the Arabic text
/// for each verse in the range. This is a UI-only widget; it does not
/// perform playback-time highlighting yet.
class RecitationVisualizer extends ConsumerWidget {
  final AyahRange range;
  final double maxHeight;

  const RecitationVisualizer({
    super.key,
    required this.range,
    this.maxHeight = 180,
  });

  Future<List<QuranAyah>> _loadAyat(WidgetRef ref) async {
    final repo = ref.read(quranRepositoryProvider);
    final futures = <Future<QuranAyah?>>[];
    for (int i = range.start; i <= range.end; i++) {
      futures.add(repo.getAyahByGlobalIndex(i));
    }
    final results = await Future.wait(futures);
    return results.whereType<QuranAyah>().toList(growable: false);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return FutureBuilder<List<QuranAyah>>(
      future: _loadAyat(ref),
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return SizedBox(
            height: maxHeight,
            child: const Center(child: CircularProgressIndicator()),
          );
        }
        final ayat = snapshot.data ?? const [];
        if (ayat.isEmpty) {
          return SizedBox(
            height: maxHeight,
            child: const Center(child: Text('No verses in selection')),
          );
        }

        // Render Arabic text right-to-left
        return Directionality(
          textDirection: TextDirection.rtl,
          child: Container(
            constraints: BoxConstraints(maxHeight: maxHeight),
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.25),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Theme.of(context).dividerColor),
            ),
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: ayat.length,
              separatorBuilder: (_, __) => const Divider(height: 12),
              itemBuilder: (context, index) {
                final a = ayat[index];
                final number = a.ayahInSurah == 0 ? a.globalIndex : a.ayahInSurah;
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$number • ',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    Expanded(
                      child: Text(
                        a.arabicText,
                        textAlign: TextAlign.start,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(height: 1.6),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }
}
