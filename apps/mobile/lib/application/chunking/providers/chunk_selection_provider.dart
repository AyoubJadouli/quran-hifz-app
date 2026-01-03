import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../domain/value_objects/ayah_range.dart';

class ChunkSelectionState {
  final AyahRange? range;
  const ChunkSelectionState({required this.range});
  const ChunkSelectionState.initial() : range = null;

  ChunkSelectionState copyWith({AyahRange? range}) =>
      ChunkSelectionState(range: range ?? this.range);
}

class ChunkSelectionNotifier extends StateNotifier<ChunkSelectionState> {
  ChunkSelectionNotifier() : super(const ChunkSelectionState.initial());

  void clear() => state = const ChunkSelectionState.initial();

  void setRange(AyahRange range) {
    state = state.copyWith(range: range);
  }
}

final chunkSelectionProvider =
    StateNotifierProvider<ChunkSelectionNotifier, ChunkSelectionState>(
        (ref) => ChunkSelectionNotifier());
