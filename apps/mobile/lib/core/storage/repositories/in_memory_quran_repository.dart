import 'dart:async';
import 'package:fpdart/fpdart.dart';
import '../../../domain/entities/surah.dart';
import '../../../domain/entities/ayah.dart';
import '../../../domain/repositories/quran_repository.dart';
import '../../../domain/failures/quran_failure.dart';
import '../../../domain/failures/failure.dart';
import 'assets_quran_loader.dart';

/// In-memory Quran repository implementing the domain interface.
/// NOTE: Placeholder implementation to unblock UI; replace with real data source later.
class InMemoryQuranRepository implements QuranRepository {
  final AssetsQuranLoader _assets = AssetsQuranLoader();
  InMemoryQuranRepository() {
    _seedSurahs();
  }

  final List<Surah> _surahs = [];
  final Map<int, Ayah> _ayahs = {}; // Key: surahNum * 1000 + ayahNum

  void _seedSurahs() {
    const predefined = [
      Surah(
        number: 1,
        arabicName: 'الفاتحة',
        translitName: 'Al-Fatiha',
        englishName: 'The Opening',
        ayahCount: 7,
        isMakki: true,
        revelationOrder: 5,
      ),
      Surah(
        number: 2,
        arabicName: 'البقرة',
        translitName: 'Al-Baqarah',
        englishName: 'The Cow',
        ayahCount: 286,
        isMakki: false,
        revelationOrder: 87,
      ),
    ];
    for (int i = 1; i <= 114; i++) {
      if (i <= predefined.length) {
        _surahs.add(predefined[i - 1]);
      } else {
        _surahs.add(
          Surah(
            number: i,
            arabicName: 'سورة $i',
            translitName: 'Surah $i',
            englishName: 'Surah $i',
            ayahCount: 100, // Placeholder
            isMakki: i % 2 == 0,
            revelationOrder: i,
          ),
        );
      }
    }
  }

  @override
  Future<Either<Failure, List<Surah>>> getAllSurahs() async {
    try {
      return right(List.unmodifiable(_surahs));
    } catch (e) {
      return left(QuranFailure('Failed to load surahs: $e'));
    }
  }

  @override
  Future<Either<Failure, Surah>> getSurah(int number) async {
    try {
      final s = _surahs.firstWhere((e) => e.number == number);
      return right(s);
    } catch (_) {
      return left(QuranFailure('Surah $number not found'));
    }
  }

  @override
  Future<Either<Failure, List<Ayah>>> getAyahsForSurah(int surahNumber) async {
    // Build from 1..ayahCount using getAyah to keep logic centralized
    final surahRes = await getSurah(surahNumber);
    return surahRes.match(
      (f) => left(f),
      (surah) async {
        final list = <Ayah>[];
        for (int i = 1; i <= surah.ayahCount; i++) {
          final ayahRes = await getAyah(surahNumber, i);
          if (ayahRes.isLeft()) {
            return left(ayahRes.getLeft().toNullable() ?? QuranFailure('Unknown failure'));
          }
          list.add(ayahRes.getRight().toNullable()!);
        }
        return right(list);
      },
    );
  }

  @override
  Future<Either<Failure, Ayah>> getAyah(int surahNumber, int ayahNumber) async {
    try {
      final key = surahNumber * 1000 + ayahNumber;
      final cached = _ayahs[key];
      if (cached != null) return right(cached);

      // Load from bundled assets if available
      await _assets.ensureLoaded();
      String? arabic = _assets.getArabic(surahNumber, ayahNumber);
      final arabicStr =
          (arabic == null || arabic.trim().isEmpty) ? 'آية $ayahNumber' : arabic;

      String? en = _assets.getEnglish(surahNumber, ayahNumber);
      if (en != null && en.trim().isEmpty) {
        en = null;
      }

      String? translit = _assets.getTransliteration(surahNumber, ayahNumber);
      if (translit != null && translit.trim().isEmpty) {
        translit = null;
      }

      final a = Ayah(
        surahNumber: surahNumber,
        ayahNumber: ayahNumber,
        arabicText: arabicStr,
        transliteration: translit ?? '',
        translations: {
          'en': en ?? 'Translation placeholder for ayah $ayahNumber',
        },
        tafsir: 'Tafsir placeholder',
      );
      _ayahs[key] = a;
      return right(a);
    } catch (e) {
      return left(QuranFailure('Failed to load ayah $surahNumber:$ayahNumber: $e'));
    }
  }

  @override
  Future<Either<Failure, List<Ayah>>> getAyahsInRange(
    int surahNumber,
    int startAyah,
    int endAyah,
  ) async {
    if (startAyah > endAyah) {
      return left(QuranFailure('Invalid range: $startAyah..$endAyah'));
    }
    final result = <Ayah>[];
    for (int i = startAyah; i <= endAyah; i++) {
      final r = await getAyah(surahNumber, i);
      if (r.isLeft()) {
        return left(r.getLeft().toNullable() ?? QuranFailure('Unknown failure'));
      }
      result.add(r.getRight().toNullable()!);
    }
    return right(result);
  }
}
