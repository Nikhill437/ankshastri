/// Mobile number numerology — sums the digits of a phone number and reduces
/// them the same way [CasePaper.numerology] reduces a date of birth.
class MobileNumerologyResult {
  const MobileNumerologyResult({
    required this.digits,
    required this.total,
    required this.mobileNumber,
  });

  final List<int> digits;

  /// Sum of every digit before reduction.
  final int total;

  /// [total] reduced to a single digit (1–9).
  final int mobileNumber;
}

/// Computes the numerology number for [mobile]. Non-digit characters
/// (spaces, dashes, a leading `+`) are ignored.
MobileNumerologyResult calculateMobileNumber(String mobile) {
  final digits = <int>[
    for (final ch in mobile.split(''))
      if (RegExp(r'\d').hasMatch(ch)) int.parse(ch),
  ];
  final total = digits.fold(0, (a, b) => a + b);
  return MobileNumerologyResult(
    digits: digits,
    total: total,
    mobileNumber: _reduce(total),
  );
}

int _reduce(int n) {
  while (n > 9) {
    n = n.toString().split('').fold(0, (a, d) => a + int.parse(d));
  }
  return n;
}
