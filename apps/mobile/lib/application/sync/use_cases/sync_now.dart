import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/sync_provider.dart';

class SyncNow {
  final StateNotifierProviderRef ref;
  SyncNow(this.ref);

  Future<void> execute() {
    return ref.read(syncProvider.notifier).start();
  }
}
