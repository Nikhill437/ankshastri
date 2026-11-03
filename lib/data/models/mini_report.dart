import 'case_paper.dart';
import 'report_edit_json.dart';

export 'case_paper.dart' show Gender, GenderLabel, Language, LanguageLabel;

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
    this.languageType,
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
  final Language? languageType;
  final DateTime dateOfBirth;
  final List<String> challenges;
  final List<String> businessNames;
  final List<String> mobileNumbers;
  final int frontCoverLayout;
  final int borderLayout;

  String get fullName => [name, middleName, surname]
      .where((p) => p != null && p.trim().isNotEmpty)
      .join(' ');

  /// Parses `GET /reports/mini-paper/{id}`'s `data` object (edit prefill).
  factory MiniReport.fromApiJson(Map<String, dynamic> json) {
    return MiniReport(
      name: json['first_name'] as String? ?? '',
      middleName: parseApiString(json['middle_name']),
      surname: json['last_name'] as String? ?? '',
      nickname1: parseApiString(json['nick_name']),
      nickname2: parseApiString(json['opt_nick_name']),
      gender: parseApiGender(json['gender']),
      languageType: parseApiLanguage(json['report_language']),
      dateOfBirth: parseApiDate(json['birth_date']) ?? DateTime.now(),
      challenges: parseApiStringList(json['challenges']),
      businessNames: parseApiStringList(json['business_name']),
      mobileNumbers: parseApiStringList(json['mobile_no']),
      frontCoverLayout: parseApiTemplateIndex(json['report_layout']),
      borderLayout: parseApiTemplateIndex(json['report_layout_border']),
    );
  }

  /// (Mulank, Bhagyank, Destiny) — reuses the Case Paper reduction.
  (int, int, int) get numerology => CasePaper(
        name: name,
        surname: surname,
        dateOfBirth: dateOfBirth,
        gender: gender,
      ).numerology;
}
