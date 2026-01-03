import 'package:fpdart/fpdart.dart';
import '../entities/surah.dart';
import '../entities/ayah.dart';
import '../failures/failure.dart';

abstract class QuranRepository {
  Future<Either<Failure, List<Surah>>> getAllSurahs();
  Future<Either<Failure, Surah>> getSurah(int number);
  Future<Either<Failure, List<Ayah>>> getAyahsForSurah(int surahNumber);
  Future<Either<Failure, Ayah>> getAyah(int surahNumber, int ayahNumber);
  Future<Either<Failure, List<Ayah>>> getAyahsInRange(int surahNumber, int startAyah, int endAyah);
}
