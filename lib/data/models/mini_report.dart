import 'case_paper.dart';

export 'case_paper.dart' show Gender, GenderLabel;

/// Input for a Mini Report (Generate Reports › Mini Report) — the combined form:
/// basic information, challenges, business names, mobile numbers and templates.
class MiniReport {
  const MiniReport({
    required this.name,
    required this.surname,
    required this.dateOfBirth,
    this.middleName,
    this.nickname1,
    this.nickname2,
    this.gender,
    this.challenges = const [],
    this.businessNames = const [],
    this.mobileNumbers = const [],
    this.frontCoverLayout = 0,
    this.borderLayout = 0,
  });

  final String name;
  final String? middleName;
  final String surname;
  final String? nickname1;
  final String? nickname2;
  final Gender? gender;
  final DateTime dateOfBirth;
  final List<String> challenges;
  final List<String> businessNames;
  final List<String> mobileNumbers;
  final int frontCoverLayout;
  final int borderLayout;

  String get fullName => [name, middleName, surname]
      .where((p) => p != null && p.trim().isNotEmpty)
      .join(' ');

  /// (Mulank, Bhagyank, Destiny) — reuses the Case Paper reduction.
  (int, int, int) get numerology =>
      CasePaper(name: name, surname: surname, dateOfBirth: dateOfBirth)
          .numerology;
}
