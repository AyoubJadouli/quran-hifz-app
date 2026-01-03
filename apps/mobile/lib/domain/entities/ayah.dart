import 'package:equatable/equatable.dart';

class Ayah extends Equatable {
  final int surahNumber;
  final int ayahNumber;
  final String arabicText;    // With tashkeel
  final String transliteration;
  final Map<String, String> translations; // languageCode -> text
  final String? tafsir;

  const Ayah({
    required this.surahNumber,
    required this.ayahNumber,
    required this.arabicText,
    required this.transliteration,
    required this.translations,
    this.tafsir,
  });

  @override
  List<Object?> get props => [surahNumber, ayahNumber, arabicText, transliteration, translations, tafsir];
}
