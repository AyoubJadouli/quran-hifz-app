import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../application/providers/quran_providers.dart';

class AyahNavigator extends ConsumerWidget {
  const AyahNavigator({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedSurah = ref.watch(selectedSurahProvider);
    final currentAyah = ref.watch(currentAyahProvider);
    final percent = ref.watch(percentProvider);

    return selectedSurah.when(
      data: (surah) => LayoutBuilder(
        builder: (context, constraints) {
          // Ultra-compact variant for very tight widths (e.g., ~120px)
          final veryTight = constraints.maxWidth <= 124;
          final tight = constraints.maxWidth <= 140;
          final iconMin = veryTight ? 28.0 : (tight ? 32.0 : 36.0);
          final iconSz = veryTight ? 16.0 : (tight ? 18.0 : 20.0);
          final fieldW = veryTight ? 36.0 : (tight ? 44.0 : 60.0);

          final iconConstraints =
              BoxConstraints(minWidth: iconMin, minHeight: iconMin);
          final isRtl = Directionality.of(context) == TextDirection.rtl;

          final prevBtn = IconButton(
            icon: Icon(Icons.remove, size: iconSz),
            onPressed: () {
              if (currentAyah > 1) {
                ref.read(currentAyahProvider.notifier).state =
                    currentAyah - 1;
              }
            },
            constraints: iconConstraints,
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            tooltip: 'Previous ayah',
          );

          final nextBtn = IconButton(
            icon: Icon(Icons.add, size: iconSz),
            onPressed: () {
              if (currentAyah < surah.ayahCount) {
                ref.read(currentAyahProvider.notifier).state =
                    currentAyah + 1;
              }
            },
            constraints: iconConstraints,
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            tooltip: 'Next ayah',
          );

          final field = SizedBox(
            width: fieldW,
            child: TextField(
              textAlign: TextAlign.center,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                border: const OutlineInputBorder(),
                // Hide suffix when ultra tight to save space
                suffixText: tight ? null : '/ ${surah.ayahCount}',
                suffixStyle: Theme.of(context).textTheme.bodySmall,
                isDense: true,
                contentPadding: EdgeInsets.symmetric(vertical: tight ? 4 : 6),
              ),
              controller:
                  TextEditingController(text: currentAyah.toString()),
              onChanged: (value) {
                final newAyah = int.tryParse(value);
                if (newAyah != null &&
                    newAyah >= 1 &&
                    newAyah <= surah.ayahCount) {
                  ref.read(currentAyahProvider.notifier).state = newAyah;
                }
              },
            ),
          );

          // In RTL, invert visual order: Next | field | Prev
          final children = isRtl
              ? <Widget>[
                  nextBtn,
                  const SizedBox(width: 6),
                  field,
                  const SizedBox(width: 6),
                  prevBtn,
                ]
              : <Widget>[
                  prevBtn,
                  const SizedBox(width: 6),
                  field,
                  const SizedBox(width: 6),
                  nextBtn,
                ];

          return Row(
            mainAxisSize: MainAxisSize.min,
            children: children,
          );
        },
      ),
      loading: () => const CircularProgressIndicator(),
      error: (error, stack) => Text('Error: $error'),
    );
  }
}
