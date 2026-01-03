import '../providers/progress_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class UpdateProgressTotals {
  final StateNotifierProviderRef ref;
  UpdateProgressTotals(this.ref);

  void execute({required int total, required int completed}) {
    ref.read(progressProvider.notifier).setTotals(
          totalChunks: total,
          completedChunks: completed,
        );
  }
}
