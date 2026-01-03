import '../../../domain/value_objects/ayah_range.dart';
import '../providers/chunk_selection_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SelectAyahRange {
  final WidgetRef ref;
  SelectAyahRange(this.ref);

  void execute(int start, int end) {
    final range = AyahRange.create(start, end);
    ref.read(chunkSelectionProvider.notifier).setRange(range);
  }
}
