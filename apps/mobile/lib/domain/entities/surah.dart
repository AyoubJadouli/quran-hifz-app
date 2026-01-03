import 'package:equatable/equatable.dart';

class Surah extends Equatable {
  final int number;           // 1-114
  final String arabicName;    // الفاتحة
  final String translitName;  // Al-Fatiha
  final String englishName;   // The Opening
  final int ayahCount;        // 7
  final bool isMakki;         // true
  final int revelationOrder;  // 5

  const Surah({
    required this.number,
    required this.arabicName,
    required this.translitName,
    required this.englishName,
    required this.ayahCount,
    required this.isMakki,
    required this.revelationOrder,
  });

  @override
  List<Object?> get props => [number, arabicName, translitName, englishName, ayahCount, isMakki, revelationOrder];
}
