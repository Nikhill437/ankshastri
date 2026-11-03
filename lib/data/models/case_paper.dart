import 'report_edit_json.dart';

/// Input for a Case Paper report (Generate Reports › Case Paper).
enum Gender { male, female, other }

extension GenderLabel on Gender {
  String get label => switch (this) {
        Gender.male => 'Male',
        Gender.female => 'Female',
        Gender.other => 'Other',
      };
}

/// Case-insensitive: the GET response uses lowercase (`"male"`) but the
/// update payload example uses the capitalized label (`"Male"`).
Gender? parseApiGender(dynamic raw) {
  if (raw is! String) return null;
  final lower = raw.toLowerCase();
  for (final g in Gender.values) {
    if (g.name == lower) return g;
  }
  return null;
}

/// Report copy language — shared by every Generate Reports form.
enum Language { english, hindi, marathi }

extension LanguageLabel on Language {
  String get label => switch (this) {
        Language.english => 'English',
        Language.hindi => 'Hindi',
        Language.marathi => 'Marathi',
      };

  /// Wire value for the `report_language` payload field.
  String get apiValue => switch (this) {
        Language.english => 'en',
        Language.hindi => 'hi',
        Language.marathi => 'mr',
      };
}

Language? parseApiLanguage(dynamic raw) {
  if (raw is! String) return null;
  for (final l in Language.values) {
    if (l.apiValue == raw) return l;
  }
  return null;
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
    this.languageType,
    this.favourableNumbers = const [],
    this.nonFavourableNumbers = const [],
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
  final Language? languageType;
  final DateTime dateOfBirth;
  final List<int> favourableNumbers;
  final List<int> nonFavourableNumbers;
  final List<String> challenges;
  final List<String> businessNames;
  final List<String> mobileNumbers;

  String get fullName => [name, middleName, surname]
      .where((p) => p != null && p.trim().isNotEmpty)
      .join(' ');

  /// Parses `GET /reports/case-paper/{id}`'s `data` object (edit prefill).
  factory CasePaper.fromApiJson(Map<String, dynamic> json) {
    return CasePaper(
      name: json['first_name'] as String? ?? '',
      middleName: parseApiString(json['middle_name']),
      surname: json['last_name'] as String? ?? '',
      nickname1: parseApiString(json['nick_name']),
      nickname2: parseApiString(json['opt_nick_name']),
      gender: parseApiGender(json['gender']),
      languageType: parseApiLanguage(json['report_language']),
      dateOfBirth: parseApiDate(json['birth_date']) ?? DateTime.now(),
      favourableNumbers: parseApiIntList(json['favourable_number']),
      nonFavourableNumbers: parseApiIntList(json['non_favourable_numbers']),
      challenges: parseApiStringList(json['challenges']),
      businessNames: parseApiStringList(json['business_name']),
      mobileNumbers: parseApiStringList(json['mobile_no']),
    );
  }

  /// (Mulank, Bhagyank, Destiny) — classic numerology reductions of the DOB.
  /// Mulank reduces the day alone; Bhagyank reduces the full day + month +
  /// year digit sum. Destiny is the Kua Number (Feng Shui life number) —
  /// derived from birth year and gender alone, not the day or month, per
  /// the standard formula: digit-root the last two year digits, then for a
  /// male subtract that from 9 (10 if born before 2000, with 0 treated as
  /// 9), or for a female add 6 (5 if born before 2000) and reduce. The
  /// result is shown negative for a male per this app's convention (e.g.
  /// 2016 → year-root 7 → male 9−7=2 → "−2"; female 7+6=13 → reduce → "4").
  (int, int, int) get numerology {
    int reduce(int n) {
      while (n > 9) {
        n = n.toString().split('').fold(0, (a, d) => a + int.parse(d));
      }
      return n;
    }

    final m = reduce(dateOfBirth.day);
    final b = reduce(dateOfBirth.day + dateOfBirth.month + dateOfBirth.year);

    final lastTwoYearDigits = dateOfBirth.year % 100;
    final yearRoot =
        reduce((lastTwoYearDigits ~/ 10) + (lastTwoYearDigits % 10));
    final bornAfter1999 = dateOfBirth.year >= 2000;

    if (gender != Gender.male) {
      final female = reduce((bornAfter1999 ? 6 : 5) + yearRoot);
      return (m, b, female);
    }

    final rawMale = (bornAfter1999 ? 9 : 10) - yearRoot;
    final male = reduce(rawMale == 0 ? 9 : rawMale);
    return (m, b, -male);
  }
}

/// One match from `POST /reports/case-paper/search` — used by Main Report's
/// "Search Casepaper" field to link an existing Case Paper.
class CasePaperSearchResult {
  const CasePaperSearchResult({
    required this.caseId,
    required this.firstName,
    this.middleName,
    required this.lastName,
    this.createdDate,
  });

  final String caseId;
  final String firstName;
  final String? middleName;
  final String lastName;
  final String? createdDate;

  String get displayName => [firstName, middleName, lastName]
      .where((p) => p != null && p.trim().isNotEmpty)
      .join(' ');

  factory CasePaperSearchResult.fromApiJson(Map<String, dynamic> json) {
    return CasePaperSearchResult(
      caseId: '${json['case_id']}',
      firstName: (json['first_name'] as String? ?? '').trim(),
      middleName: parseApiString(json['middle_name']),
      lastName: (json['last_name'] as String? ?? '').trim(),
      createdDate: parseApiString(json['created_date']),
    );
  }
}
