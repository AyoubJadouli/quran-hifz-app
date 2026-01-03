import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/surah.dart';
import '../../domain/entities/ayah.dart';
import '../../domain/repositories/quran_repository.dart';
import '../providers/repository_providers.dart';
import '../../core/constants/quran_constants.dart';
import 'settings_providers.dart';
import 'session_providers.dart';

final selectedSurahProvider =
    StateNotifierProvider<SelectedSurahNotifier, AsyncValue<Surah>>((ref) {
  final repo = ref.watch(quranRepositoryProvider);
  return SelectedSurahNotifier(repo);
});

class SelectedSurahNotifier extends StateNotifier<AsyncValue<Surah>> {
  final QuranRepository _repo;

  SelectedSurahNotifier(this._repo) : super(const AsyncValue.loading()) {
    _loadInitialSurah();
  }

  Future<void> _loadInitialSurah() async {
    state = const AsyncValue.loading();
    final result = await _repo.getSurah(1); // Default to Al-Fatiha
    state = result.fold(
      (failure) => AsyncValue.error(failure, StackTrace.current),
      (surah) => AsyncValue.data(surah),
    );
  }

  Future<void> selectSurahByNumber(int number) async {
    state = const AsyncValue.loading();
    final result = await _repo.getSurah(number);
    state = result.fold(
      (failure) => AsyncValue.error(failure, StackTrace.current),
      (surah) => AsyncValue.data(surah),
    );
  }
}

final currentAyahProvider = StateProvider<int>((ref) => 1);

final allSurahsProvider = FutureProvider<List<Surah>>((ref) async {
  final repo = ref.read(quranRepositoryProvider);
  final res = await repo.getAllSurahs();
  return res.fold(
    (failure) => throw failure,
    (list) => list,
  );
});

final currentAyahsProvider = FutureProvider<List<Ayah>>((ref) async {
  final surah = ref.watch(selectedSurahProvider).value;
  final currentAyah = ref.watch(currentAyahProvider);
  if (surah == null) return [];
  final repo = ref.watch(quranRepositoryProvider);
  final result =
      await repo.getAyahsInRange(surah.number, currentAyah, currentAyah);
  return result.fold(
    (failure) => throw failure,
    (ayahs) => ayahs,
  );
});

/// Derived providers for chunk navigation and global progress

/// Current chunk [start,end] within selected surah using config.chunkSize
final chunkRangeProvider = Provider<(int start, int end)>((ref) {
  final surah = ref.watch(selectedSurahProvider).value;
  final currentAyah = ref.watch(currentAyahProvider);
  final cfg = ref.watch(configProvider);
  if (surah == null) return (1, 1);
  final (start, end) = QuranConstants.chunkRange(
    currentAyah,
    cfg.chunkSize,
    surah.ayahCount,
  );
  return (start, end);
});

/// Global progress across the Quran (0.0..1.0)
final percentProvider = Provider<double>((ref) {
  final surah = ref.watch(selectedSurahProvider).value;
  final currentAyah = ref.watch(currentAyahProvider);
  if (surah == null) return 0.0;
  return QuranConstants.percentOfQuran(surah.number, currentAyah);
});

/// Next chunk start (clamped within surah)
final nextChunkStartProvider = Provider<int>((ref) {
  final surah = ref.watch(selectedSurahProvider).value;
  final (start, end) = ref.watch(chunkRangeProvider);
  if (surah == null) return 1;
  final nextStart = end + 1;
  return nextStart <= surah.ayahCount ? nextStart : surah.ayahCount;
});

/// Actions for navigation
final goToNextChunkProvider = Provider<void Function()>((ref) {
  return () {
    final surah = ref.read(selectedSurahProvider).value;
    if (surah == null) return;
    final (start, end) = ref.read(chunkRangeProvider);

    // forward animation for next chunk
    ref.read(navDirectionProvider.notifier).state = 1;

    // Same-surah advance
    if (end < surah.ayahCount) {
      ref.read(currentAyahProvider.notifier).state = end + 1;
      // proactively invalidate to force recompute on web
      ref.invalidate(currentAyahsProvider);
      return;
    }

    // Cross-surah: go to first ayah of next surah
    if (surah.number < 114) {
      ref.read(currentAyahProvider.notifier).state = 1;
      // chain invalidate after switching surah
      ref
          .read(selectedSurahProvider.notifier)
          .selectSurahByNumber(surah.number + 1)
          .whenComplete(() {
        ref.invalidate(currentAyahsProvider);
      });
    } else {
      // Already at last surah: keep at last ayah
      ref.read(currentAyahProvider.notifier).state = surah.ayahCount;
      ref.invalidate(currentAyahsProvider);
    }
  };
});

final goToPrevAyahProvider = Provider<void Function()>((ref) {
  return () {
    final surah = ref.read(selectedSurahProvider).value;
    if (surah == null) return;
    final curr = ref.read(currentAyahProvider);
    if (curr > 1) {
      // backward animation
      ref.read(navDirectionProvider.notifier).state = -1;
      ref.read(currentAyahProvider.notifier).state = curr - 1;
      ref.invalidate(currentAyahsProvider);
    }
  };
});

final goToNextAyahProvider = Provider<void Function()>((ref) {
  return () {
    final surah = ref.read(selectedSurahProvider).value;
    if (surah == null) return;
    final curr = ref.read(currentAyahProvider);
    if (curr < surah.ayahCount) {
      // forward animation
      ref.read(navDirectionProvider.notifier).state = 1;
      ref.read(currentAyahProvider.notifier).state = curr + 1;
      ref.invalidate(currentAyahsProvider);
    }
  };
});
