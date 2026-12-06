import 'package:attendance_management/core/utils/string_similar.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('StringSimilar.jaccardSimilarity', () {
    test('returns 1 for identical strings', () {
      expect(StringSimilar.jaccardSimilarity('Fosti', 'fosti'), 1);
    });

    test('returns 1 when both strings are empty', () {
      expect(StringSimilar.jaccardSimilarity('', ''), 1);
    });

    test('returns 0 for unrelated strings', () {
      expect(StringSimilar.jaccardSimilarity('abc', 'xyz'), 0);
    });

    test('is case-insensitive', () {
      expect(StringSimilar.jaccardSimilarity('ATTENDANCE', 'attendance'), 1);
    });
  });
}
