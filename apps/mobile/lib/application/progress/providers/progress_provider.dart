import 'package:flutter_riverpod/flutter_riverpod.dart';

class ProgressState {
  final int totalChunks;
  final int completedChunks;
  final DateTime? lastUpdated;

  const ProgressState({
    required this.totalChunks,
    required this.completedChunks,
    required this.lastUpdated,
  });

  const ProgressState.initial()
      : totalChunks = 0,
        completedChunks = 0,
        lastUpdated = null;

  double get completionRatio =>
      totalChunks == 0 ? 0.0 : (completedChunks / totalChunks).clamp(0, 1);

  ProgressState copyWith({int? totalChunks, int? completedChunks, DateTime? lastUpdated}) {
    return ProgressState(
      totalChunks: totalChunks ?? this.totalChunks,
      completedChunks: completedChunks ?? this.completedChunks,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }
}

class ProgressNotifier extends StateNotifier<ProgressState> {
  ProgressNotifier() : super(const ProgressState.initial());

  void setTotals({required int totalChunks, required int completedChunks}) {
    state = state.copyWith(
      totalChunks: totalChunks,
      completedChunks: completedChunks,
      lastUpdated: DateTime.now(),
    );
  }

  void incrementCompleted() {
    state = state.copyWith(
      completedChunks: state.completedChunks + 1,
      lastUpdated: DateTime.now(),
    );
  }
}

final progressProvider =
    StateNotifierProvider<ProgressNotifier, ProgressState>((ref) => ProgressNotifier());
