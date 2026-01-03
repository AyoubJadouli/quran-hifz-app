import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../domain/entities/ayah.dart';
import '../../../application/providers/quran_providers.dart';

class ArabicVerse extends ConsumerWidget {
  final Ayah ayah;
  final VoidCallback? onTap;

  const ArabicVerse({
    super.key,
    required this.ayah,
    this.onTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GestureDetector(
      onTap: onTap,
      child: Semantics(
        label: 'Ayah ${ayah.ayahNumber} of Surah ${ayah.surahNumber}',
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: SelectableText.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: ayah.arabicText,
                  style: TextStyle(
                    fontSize: 28,
                    height: 2.2,
                    wordSpacing: 4,
                    color: Theme.of(context).textTheme.bodyLarge?.color,
                  ),
                ),
                // Ayah end marker
                TextSpan(
                  text: ' ﴿${ayah.ayahNumber}﴾',
                  style: TextStyle(
                    fontSize: 20,
                    color: Theme.of(context).colorScheme.secondary,
                  ),
                ),
              ],
            ),
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 28),
          ),
        ),
      ),
    );
  }
}
