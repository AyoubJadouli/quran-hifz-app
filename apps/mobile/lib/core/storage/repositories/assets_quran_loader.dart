import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;

/// Lazy loader/cacher for Quran text and translations from bundled asset JSON.
/// Expects assets declared in pubspec:
///  - assets/quran/arabic/quran-uthmani.json
///  - assets/quran/en/en.sahih.json (optional; falls back if missing)
class AssetsQuranLoader {
  bool _loaded = false;

  // Maps: surah -> (ayah -> text)
  final Map<int, Map<int, String>> _arabic = {};
  final Map<int, Map<int, String>> _en = {};
  final Map<int, Map<int, String>> _translit = {};

  Future<void> ensureLoaded() async {
    if (_loaded) return;
    await _loadArabic();
    await _loadEnglish(); // best-effort
    await _loadTransliteration(); // best-effort
    _loaded = true;
  }

  String? getArabic(int surah, int ayah) {
    final m = _arabic[surah];
    return m != null ? m[ayah] : null;
  }

  String? getEnglish(int surah, int ayah) {
    final m = _en[surah];
    return m != null ? m[ayah] : null;
  }

  String? getTransliteration(int surah, int ayah) {
    final m = _translit[surah];
    return m != null ? m[ayah] : null;
  }

  Future<void> _loadArabic() async {
    try {
      final raw = await rootBundle.loadString('assets/quran/arabic/quran-uthmani.json');
      final json = jsonDecode(raw) as Map<String, dynamic>;
      // alquran.cloud schema: { data: { surahs: [ { number: 1, ayahs: [ { numberInSurah?, number?, text }, ... ] }, ... ] } }
      final data = json['data'] as Map<String, dynamic>? ?? {};
      final surahs = data['surahs'] as List<dynamic>? ?? const [];
      for (final s in surahs) {
        final sm = s as Map<String, dynamic>;
        final surahNum = (sm['number'] ?? 0) as int;
        final ayahs = sm['ayahs'] as List<dynamic>? ?? const [];
        final ayahMap = <int, String>{};
        for (final a in ayahs) {
          final am = a as Map<String, dynamic>;
          // Some payloads use 'numberInSurah', some just 'number' (global). Prefer numberInSurah.
          final ayahNum = (am['numberInSurah'] ?? am['number'] ?? 0) as int;
          final text = (am['text'] ?? '') as String;
          if (ayahNum > 0) {
            ayahMap[ayahNum] = text;
          }
        }
        if (surahNum > 0 && ayahMap.isNotEmpty) {
          _arabic[surahNum] = ayahMap;
        }
      }
    } catch (_) {
      // Fallback seed for web/dev when asset fetch fails: Surah Al-Fatiha (1)
      _arabic[1] = {
        1: 'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
        2: 'الْحَمْدُ لِلَّهِ رَبِّ الْعَالَمِينَ',
        3: 'الرَّحْمَٰنِ الرَّحِيمِ',
        4: 'مَالِكِ يَوْمِ الدِّينِ',
        5: 'إِيَّاكَ نَعْبُدُ وَإِيَّاكَ نَسْتَعِينُ',
        6: 'اهْدِنَا الصِّرَاطَ الْمُسْتَقِيمَ',
        7: 'صِرَاطَ الَّذِينَ أَنْعَمْتَ عَلَيْهِمْ غَيْرِ الْمَغْضُوبِ عَلَيْهِمْ وَلَا الضَّالِّينَ',
      };
    }
  }

  Future<void> _loadEnglish() async {
    // Pick Sahih translation if present
    const path = 'assets/quran/en/en.sahih.json';
    try {
      final raw = await rootBundle.loadString(path);
      final json = jsonDecode(raw) as Map<String, dynamic>;
      final data = json['data'] as Map<String, dynamic>? ?? {};
      final surahs = data['surahs'] as List<dynamic>? ?? const [];
      for (final s in surahs) {
        final sm = s as Map<String, dynamic>;
        final surahNum = (sm['number'] ?? 0) as int;
        final ayahs = sm['ayahs'] as List<dynamic>? ?? const [];
        final ayahMap = <int, String>{};
        for (final a in ayahs) {
          final am = a as Map<String, dynamic>;
          final ayahNum = (am['numberInSurah'] ?? am['number'] ?? 0) as int;
          final text = (am['text'] ?? '') as String;
          if (ayahNum > 0) {
            ayahMap[ayahNum] = text;
          }
        }
        if (surahNum > 0 && ayahMap.isNotEmpty) {
          _en[surahNum] = ayahMap;
        }
      }
    } catch (_) {
      // optional translation; ignore on failure
    }
  }

  Future<void> _loadTransliteration() async {
    // Attempt English transliteration if available
    const path = 'assets/quran/transliteration/en.transliteration.json';
    try {
      final raw = await rootBundle.loadString(path);
      final json = jsonDecode(raw) as Map<String, dynamic>;
      final data = json['data'] as Map<String, dynamic>? ?? {};
      final surahs = data['surahs'] as List<dynamic>? ?? const [];
      for (final s in surahs) {
        final sm = s as Map<String, dynamic>;
        final surahNum = (sm['number'] ?? 0) as int;
        final ayahs = sm['ayahs'] as List<dynamic>? ?? const [];
        final ayahMap = <int, String>{};
        for (final a in ayahs) {
          final am = a as Map<String, dynamic>;
          final ayahNum = (am['numberInSurah'] ?? am['number'] ?? 0) as int;
          final text = (am['text'] ?? '') as String;
          if (ayahNum > 0) {
            ayahMap[ayahNum] = text;
          }
        }
        if (surahNum > 0 && ayahMap.isNotEmpty) {
          _translit[surahNum] = ayahMap;
        }
      }
    } catch (_) {
      // optional transliteration; ignore on failure
    }
  }
}
