class QuranAyah {
  final int globalIndex; // 1..6236
  final int surah;
  final int ayahInSurah;
  final String arabicText;

  const QuranAyah({
    required this.globalIndex,
    required this.surah,
    required this.ayahInSurah,
    required this.arabicText,
  });
}
