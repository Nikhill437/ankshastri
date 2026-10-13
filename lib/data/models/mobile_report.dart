import 'case_paper.dart';
import 'report_edit_json.dart';

export 'case_paper.dart' show Language, LanguageLabel;

/// Input for a Mobile Report (Generate Reports › Mobile Report).
class MobileReport {
  const MobileReport({
    required this.name,
    required this.surname,
    this.middleName,
    this.languageType,
    this.mobileNumbers = const [],
    this.frontCoverLayout = 0,
    this.borderLayout = 0,
  });

  final String name;
  final String? middleName;
  final String surname;
  final Language? languageType;
  final List<String> mobileNumbers;

  /// Index into the Front Cover Layout template gallery.
  final int frontCoverLayout;

  /// Index into the Border Layout template gallery.
  final int borderLayout;

  String get fullName => [name, middleName, surname]
      .where((p) => p != null && p.trim().isNotEmpty)
      .join(' ');

  /// Parses `GET /reports/mobile-paper/{id}`'s `data` object (edit prefill).
  factory MobileReport.fromApiJson(Map<String, dynamic> json) {
    return MobileReport(
      name: json['first_name'] as String? ?? '',
      middleName: parseApiString(json['middle_name']),
      surname: json['last_name'] as String? ?? '',
      languageType: parseApiLanguage(json['report_language']),
      mobileNumbers: parseApiStringList(json['mobile_no']),
      frontCoverLayout: parseApiTemplateIndex(json['report_layout']),
      borderLayout: parseApiTemplateIndex(json['report_layout_border']),
    );
  }
}
