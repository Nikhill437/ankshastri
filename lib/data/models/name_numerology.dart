/// Chaldean numerology — the letter→number system used across this app's
/// astrology tooling (favourable/non-favourable alphabets on the Main Report
/// reuse the same mapping). Unlike Pythagorean numerology, no letter maps to
/// 9.
const Map<String, int> chaldeanLetterValues = {
  'A': 1, 'I': 1, 'J': 1, 'Q': 1, 'Y': 1,
  'B': 2, 'K': 2, 'R': 2,
  'C': 3, 'G': 3, 'L': 3, 'S': 3,
  'D': 4, 'M': 4, 'T': 4,
  'E': 5, 'H': 5, 'N': 5, 'X': 5,
  'U': 6, 'V': 6, 'W': 6,
  'O': 7, 'Z': 7,
  'F': 8, 'P': 8,
};

/// One computed letter in a name — the character and its Chaldean value.
typedef NameLetterValue = (String letter, int value);

/// Result of reducing a name to its Chaldean name number.
class NameNumerologyResult {
  const NameNumerologyResult({
    required this.letters,
    required this.total,
    required this.nameNumber,
  });

  final List<NameLetterValue> letters;

  /// Sum of every letter's Chaldean value before reduction.
  final int total;

  /// [total] reduced to a single digit (1–9).
  final int nameNumber;
}

/// Computes the Chaldean name number for [name]. Non-letter characters
/// (spaces, punctuation) are ignored.
NameNumerologyResult calculateChaldeanName(String name) {
  final letters = <NameLetterValue>[];
  var total = 0;
  for (final ch in name.toUpperCase().split('')) {
    final value = chaldeanLetterValues[ch];
    if (value == null) continue;
    letters.add((ch, value));
    total += value;
  }
  return NameNumerologyResult(
    letters: letters,
    total: total,
    nameNumber: _reduce(total),
  );
}

int _reduce(int n) {
  while (n > 9) {
    n = n.toString().split('').fold(0, (a, d) => a + int.parse(d));
  }
  return n;
}
