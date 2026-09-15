/// Input for a Case Paper report (Generate Reports › Case Paper).
enum Gender { male, female, other }

extension GenderLabel on Gender {
  String get label => switch (this) {
        Gender.male => 'Male',
        Gender.female => 'Female',
        Gender.other => 'Other',
      };
}

class CasePaper {
  const CasePaper({
    required this.name,
    required this.surname,
    required this.dateOfBirth,
    this.middleName,
    this.nickname1,
    this.nickname2,
    this.gender,
    this.favourableNumbers,
    this.nonFavourableNumbers,
    this.challenges = const [],
    this.businessNames = const [],
    this.mobileNumbers = const [],
  });

  final String name;
  final String? middleName;
  final String surname;
  final String? nickname1;
  final String? nickname2;
  final Gender? gender;
  final DateTime dateOfBirth;
  final String? favourableNumbers;
  final String? nonFavourableNumbers;
  final List<String> challenges;
  final List<String> businessNames;
  final List<String> mobileNumbers;

  String get fullName => [name, middleName, surname]
      .where((p) => p != null && p.trim().isNotEmpty)
      .join(' ');

  /// (Mulank, Bhagyank, Destiny) — classic numerology reductions of the DOB.
  (int, int, int) get numerology {
    int reduce(int n) {
      while (n > 9) {
        n = n.toString().split('').fold(0, (a, d) => a + int.parse(d));
      }
      return n;
    }

    final m = reduce(dateOfBirth.day);
    final b = reduce(dateOfBirth.day + dateOfBirth.month + dateOfBirth.year);
    final d = reduce(dateOfBirth.month + dateOfBirth.year);
    return (m, b, d);
  }
}
