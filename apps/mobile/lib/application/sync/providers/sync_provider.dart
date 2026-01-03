import 'package:flutter_riverpod/flutter_riverpod.dart';

class SyncState {
  final bool isSyncing;
  final DateTime? lastSync;
  const SyncState({required this.isSyncing, required this.lastSync});

  const SyncState.initial() : isSyncing = false, lastSync = null;

  SyncState copyWith({bool? isSyncing, DateTime? lastSync}) =>
      SyncState(isSyncing: isSyncing ?? this.isSyncing, lastSync: lastSync ?? this.lastSync);
}

class SyncNotifier extends StateNotifier<SyncState> {
  SyncNotifier() : super(const SyncState.initial());

  Future<void> start() async {
    if (state.isSyncing) return;
    state = state.copyWith(isSyncing: true);
    // Simulated work
    await Future<void>.delayed(const Duration(milliseconds: 500));
    state = state.copyWith(isSyncing: false, lastSync: DateTime.now());
  }
}

final syncProvider =
    StateNotifierProvider<SyncNotifier, SyncState>((ref) => SyncNotifier());
