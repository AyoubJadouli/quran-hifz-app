import 'package:flutter_test/flutter_test.dart';
import 'package:quran_hifz_mobile/domain/value_objects/ayah_range.dart';

void main() {
  group('AyahRange', () {
    test('creates valid range', () {
      final r = AyahRange.create(1, 7);
      expect(r.start, 1);
      expect(r.end, 7);
    });

    test('throws on end < start', () {
      expect(() => AyahRange.create(10, 5), throwsArgumentError);
    });

    test('throws on out of bounds low', () {
      expect(() => AyahRange.create(0, 7), throwsArgumentError);
    });

    test('throws on out of bounds high', () {
      expect(() => AyahRange.create(1, 7000), throwsArgumentError);
    });
  });
}
