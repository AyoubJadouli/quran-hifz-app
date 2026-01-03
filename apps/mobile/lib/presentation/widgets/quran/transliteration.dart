import 'package:flutter/material.dart';
import '../../../domain/entities/ayah.dart';

class Transliterations extends StatelessWidget {
  final Ayah ayah;

  const Transliterations({
    super.key,
    required this.ayah,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Text(
          ayah.transliteration,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontStyle: FontStyle.italic,
            fontSize: 16,
            height: 1.6,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
