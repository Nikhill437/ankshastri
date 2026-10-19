import 'package:flutter_test/flutter_test.dart';

import 'package:ankshastri/data/models/name_numerology.dart';

void main() {
  group('calculatePlaneCounts', () {
    test('counts letters on each plane', () {
      // K→I, I→E, R→E, A→M, N→M
      final result = calculatePlaneCounts('KIRAN');

      expect(result.m, 2);
      expect(result.p, 0);
      expect(result.e, 2);
      expect(result.i, 1);
      expect(result.letters, [
        ('K', 'I'),
        ('I', 'E'),
        ('R', 'E'),
        ('A', 'M'),
        ('N', 'M'),
      ]);
    });

    test('ignores spaces and punctuation entirely', () {
      final withSpaces = calculatePlaneCounts('KIRAN RAO');
      final withoutSpaces = calculatePlaneCounts('KIRANRAO');

      expect(withSpaces.letters, withoutSpaces.letters);
      expect(withSpaces.m, withoutSpaces.m);
    });

    test('every A-Z letter has a plane — none fall back to "0"', () {
      for (final letter in 'ABCDEFGHIJKLMNOPQRSTUVWXYZ'.split('')) {
        expect(planeByLetter.containsKey(letter), isTrue, reason: letter);
      }
    });

    test('empty or non-letter input yields all-zero counts', () {
      final result = calculatePlaneCounts('123 !!');

      expect(result.m, 0);
      expect(result.p, 0);
      expect(result.e, 0);
      expect(result.i, 0);
      expect(result.letters, isEmpty);
    });
  });
}
