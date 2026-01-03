import 'package:equatable/equatable.dart';
import 'ayah.dart';

class Chunk extends Equatable {
  final String id;
  final int surahNumber;
  final int startAyah;
  final int endAyah;
  final List<Ayah> ayat;

  const Chunk({
    required this.id,
    required this.surahNumber,
    required this.startAyah,
    required this.endAyah,
    required this.ayat,
  });

  @override
  List<Object?> get props => [id, surahNumber, startAyah, endAyah, ayat];
}
