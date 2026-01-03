// Core constants for Quran structure and helpers.
// Source: Standard Uthmani mushaf ayah counts per surah (1..114).
// totalAyat = 6236

import 'dart:math';

class QuranConstants {
  // Index by (surahNumber - 1)
  static const List<int> ayahCounts = [
    7, 286, 200, 176, 120, 165, 206, 75, 129, 109, 123, 111, 43, 52, 99, 128,
    111, 110, 98, 135, 112, 78, 118, 64, 77, 227, 93, 88, 69, 60, 34, 30, 73,
    54, 45, 83, 182, 88, 75, 85, 54, 53, 89, 59, 37, 35, 38, 29, 18, 45, 60,
    49, 62, 55, 78, 96, 29, 22, 24, 13, 14, 11, 11, 18, 12, 12, 30, 52, 52, 44,
    28, 28, 20, 56, 40, 31, 50, 40, 46, 42, 29, 19, 36, 25, 22, 17, 19, 26, 30,
    20, 15, 21, 11, 8, 8, 19, 5, 8, 8, 11, 11, 8, 3, 9, 5, 4, 7, 3, 6, 3, 5, 4,
    5, 6,
  ];

  static const int totalAyat = 6236;

  // Runtime prefix sums to compute global ayah index quickly.
  static List<int> runtimePrefix() {
    final p = List<int>.filled(ayahCounts.length + 1, 0);
    for (int i = 0; i < ayahCounts.length; i++) {
      p[i + 1] = p[i] + ayahCounts[i];
    }
    return p;
  }

  /// Returns the global ayah index (1-based) for (surah, ayah).
  static int globalAyahIndex(int surahNumber, int ayahNumber) {
    final p = runtimePrefix();
    final sIdx = surahNumber.clamp(1, 114) - 1;
    final aIdx = ayahNumber.clamp(1, ayahCounts[sIdx]);
    return p[sIdx] + aIdx;
  }

  /// Returns [start, end] ayah numbers (1-based, inclusive) for the chunk that contains currentAyah,
  /// given chunkSize and max ayah count for the surah.
  static (int start, int end) chunkRange(int currentAyah, int chunkSize, int ayahCount) {
    final base = ((currentAyah - 1) ~/ max(1, chunkSize)) * chunkSize + 1;
    final end = min(base + chunkSize - 1, ayahCount);
    return (base, end);
  }

  static double percentOfQuran(int surahNumber, int ayahNumber) {
    final idx = globalAyahIndex(surahNumber, ayahNumber);
    return idx / totalAyat;
  }
}
