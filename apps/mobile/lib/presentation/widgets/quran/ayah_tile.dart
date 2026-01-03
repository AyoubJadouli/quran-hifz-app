import 'package:flutter/material.dart';

class AyahTile extends StatelessWidget {
  final int surah;
  final int ayah;
  final String text;
  final VoidCallback? onTap;

  const AyahTile({
    super.key,
    required this.surah,
    required this.ayah,
    required this.text,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(
        text,
        textDirection: TextDirection.rtl,
        style: const TextStyle(fontSize: 18),
      ),
      subtitle: Text('Surah $surah • Ayah $ayah'),
      onTap: onTap,
    );
  }
}
