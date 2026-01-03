import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../domain/entities/surah.dart';
import '../../../application/providers/quran_providers.dart';

class SurahSelector extends ConsumerWidget {
  const SurahSelector({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final surahsAsync = ref.watch(allSurahsProvider);
    final selectedSurah = ref.watch(selectedSurahProvider);

    return surahsAsync.when(
      data: (surahs) => DropdownButtonHideUnderline(
        child: DropdownButton<Surah>(
          isExpanded: true,
          value: selectedSurah.value,
          items: surahs.map((surah) => DropdownMenuItem(
            value: surah,
            child: Text(
              '${surah.number}. ${surah.englishName} (${surah.arabicName})',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          )).toList(),
          onChanged: (Surah? newSurah) {
            if (newSurah != null) {
              ref.read(selectedSurahProvider.notifier).selectSurahByNumber(newSurah.number);
            }
          },
          icon: const Icon(Icons.arrow_drop_down),
        ),
      ),
      loading: () => const CircularProgressIndicator(),
      error: (error, stack) => Text('Error: $error'),
    );
  }
}
