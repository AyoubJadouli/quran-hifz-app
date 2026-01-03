class AyahRange {
  final int start; // global index
  final int end;   // global index

  AyahRange._(this.start, this.end);

  factory AyahRange.create(int start, int end) {
    if (start < 1 || end > 6236) {
      throw ArgumentError('AyahRange out of bounds');
    }
    if (end < start) {
      throw ArgumentError('AyahRange invalid: end < start');
    }
    return AyahRange._(start, end);
  }
}
