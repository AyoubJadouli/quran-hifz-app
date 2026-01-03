import '../models/quran_ayah.dart';

/// Minimal repository to access Quran text (in-memory or local source).
abstract class QuranRepository {
  Future<QuranAyah?> getAyahByGlobalIndex(int index);
}
