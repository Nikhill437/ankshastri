import 'package:flutter_test/flutter_test.dart';

import 'package:ankshastri/data/models/case_paper.dart';

void main() {
  group('CasePaper.numerology', () {
    test('female: Destiny is the Kua Number for the birth year (2016 → 4)',
        () {
      final cp = CasePaper(
        name: 'A',
        surname: 'B',
        dateOfBirth: DateTime(2016, 12, 28),
        gender: Gender.female,
      );
      expect(cp.numerology, (1, 4, 4));
    });

    test('male: Destiny is the negated Kua Number for the birth year '
        '(2016 → -2)', () {
      final cp = CasePaper(
        name: 'A',
        surname: 'B',
        dateOfBirth: DateTime(2016, 12, 28),
        gender: Gender.male,
      );
      expect(cp.numerology, (1, 4, -2));
    });

    test('Destiny depends only on birth year, not day or month', () {
      final cp = CasePaper(
        name: 'A',
        surname: 'B',
        dateOfBirth: DateTime(2016, 12, 26),
        gender: Gender.female,
      );
      // Same year (2016) as the test above → same Destiny (4), even though
      // Mulank/Bhagyank differ because the day changed.
      expect(cp.numerology, (8, 2, 4));
    });

    test('unspecified gender falls back to the female Destiny formula', () {
      final cp = CasePaper(
        name: 'A',
        surname: 'B',
        dateOfBirth: DateTime(2016, 12, 28),
      );
      expect(cp.numerology, (1, 4, 4));
    });

    test('male born 2000+ whose Kua Number would be 0 uses 9 instead', () {
      // Year 2018: last-two-digit root is 1+8=9, so 9-9=0 → overridden to 9.
      final cp = CasePaper(
        name: 'A',
        surname: 'B',
        dateOfBirth: DateTime(2018, 5, 10),
        gender: Gender.male,
      );
      expect(cp.numerology.$3, -9);
    });

    test('pre-2000 birth years use the 10/5 offsets instead of 9/6', () {
      // Year 1990: last-two-digit root is 9+0=9.
      final female = CasePaper(
        name: 'A',
        surname: 'B',
        dateOfBirth: DateTime(1990, 5, 10),
        gender: Gender.female,
      );
      final male = CasePaper(
        name: 'A',
        surname: 'B',
        dateOfBirth: DateTime(1990, 5, 10),
        gender: Gender.male,
      );
      expect(female.numerology.$3, 5); // reduce(5 + 9) = reduce(14) = 5
      expect(male.numerology.$3, -1); // 10 - 9 = 1
    });
  });
}
