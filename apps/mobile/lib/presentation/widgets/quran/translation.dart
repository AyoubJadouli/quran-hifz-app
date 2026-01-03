import 'package:flutter/material.dart';
import '../../../domain/entities/ayah.dart';

class Translation extends StatefulWidget {
  final Ayah ayah;

  const Translation({
    super.key,
    required this.ayah,
  });

  @override
  State<Translation> createState() => _TranslationState();
}

class _TranslationState extends State<Translation> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final translations = widget.ayah.translations;
    final tafsir = widget.ayah.tafsir;

    return Column(
      children: [
        InkWell(
          onTap: () {
            setState(() {
              _isExpanded = !_isExpanded;
            });
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    translations['en'] ?? 'Translation not available',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
                Icon(_isExpanded ? Icons.expand_less : Icons.expand_more),
              ],
            ),
          ),
        ),
        if (_isExpanded) ...[
          if (tafsir != null) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'Tafsir: $tafsir',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
          // Tabs for multiple translations if available
          if (translations.length > 1)
            DefaultTabController(
              length: translations.length - 1, // Exclude 'en' if already shown
              child: Column(
                children: [
                  const TabBar(
                    tabs: [Tab(text: 'Other'), Tab(text: 'Tafsir')], // Placeholder
                  ),
                  SizedBox(
                    height: 100,
                    child: TabBarView(
                      children: translations.entries
                          .skip(1)
                          .map((entry) => Padding(
                                padding: const EdgeInsets.all(16),
                                child: Text(entry.value),
                              ))
                          .toList(),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 16),
        ],
      ],
    );
  }
}
