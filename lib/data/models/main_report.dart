import 'case_paper.dart';
import 'report_edit_json.dart';

export 'case_paper.dart' show Language, LanguageLabel;

/// One entry in the Main Report's "Name Syn Options" group.
class NameSynOption {
  const NameSynOption({
    this.firstName = '',
    this.middleName = '',
    this.surname = '',
  });

  final String firstName;
  final String middleName;
  final String surname;

  NameSynOption copyWith({
    String? firstName,
    String? middleName,
    String? surname,
  }) =>
      NameSynOption(
        firstName: firstName ?? this.firstName,
        middleName: middleName ?? this.middleName,
        surname: surname ?? this.surname,
      );

  bool get isBlank =>
      firstName.trim().isEmpty &&
      middleName.trim().isEmpty &&
      surname.trim().isEmpty;

  String get displayName => [firstName, middleName, surname]
      .where((p) => p.trim().isNotEmpty)
      .join(' ');
}

/// Input for a Main Report (Generate Reports › Main Report) — the platform's
/// most detailed report form.
class MainReport {
  const MainReport({
    required this.caseDate,
    required this.nameSynOptions,
    this.linkedCasePaper,
    this.languageType,
    this.businessNameSyncs = const [],
    this.physicalRemedy,
    this.vastuRemedy,
    this.vedicRemedy,
    this.favourableNumbers,
    this.nonFavourableNumbers,
    this.favourableDates,
    this.nonFavourableDates,
    this.favourableColors,
    this.nonFavourableColors,
    this.favourableAlphabets,
    this.nonFavourableAlphabets,
    this.emailSuggestions,
    this.mobileNumberSuggestions,
    this.suggestedTotalForMobile,
    this.suggestedHouseNumbers,
    this.suggestedAccountNumber,
    this.otherRemedies,
    this.frontCoverLayout = 0,
    this.borderLayout = 0,
  });

  // Case Paper
  final DateTime caseDate;
  final String? linkedCasePaper;
  final Language? languageType;

  // Name Syn Options
  final List<NameSynOption> nameSynOptions;

  // Business
  final List<String> businessNameSyncs;

  // Remedies
  final String? physicalRemedy;
  final String? vastuRemedy;
  final String? vedicRemedy;

  // Numbers
  final String? favourableNumbers;
  final String? nonFavourableNumbers;

  // Dates
  final String? favourableDates;
  final String? nonFavourableDates;

  // Colors
  final String? favourableColors;
  final String? nonFavourableColors;

  // Alphabets
  final String? favourableAlphabets;
  final String? nonFavourableAlphabets;

  // Suggestions
  final String? emailSuggestions;
  final String? mobileNumberSuggestions;
  final String? suggestedTotalForMobile;
  final String? suggestedHouseNumbers;
  final String? suggestedAccountNumber;
  final String? otherRemedies;

  // Templates
  final int frontCoverLayout;
  final int borderLayout;

  String get clientName {
    final first = nameSynOptions.firstWhere(
      (o) => !o.isBlank,
      orElse: () => const NameSynOption(),
    );
    return first.displayName.isEmpty ? 'Main Report' : first.displayName;
  }

  /// Parses `GET /reports/main-paper/{id}`'s `data` object (edit prefill).
  ///
  /// `name_syn_opt`/`b_name_syn_opt`/`remedies` are stored as whatever this
  /// app's own create payload sent (a flat joined string, not structured
  /// JSON — see [ApiReportRepository.createMainReport]), so they're parsed
  /// back using that same format. Unrecognised/empty content just yields an
  /// empty list rather than guessing.
  factory MainReport.fromApiJson(Map<String, dynamic> json) {
    final primary = NameSynOption(
      firstName: json['first_name'] as String? ?? '',
      middleName: parseApiString(json['middle_name']) ?? '',
      surname: json['last_name'] as String? ?? '',
    );
    final nameSynOptions = [
      if (!primary.isBlank) primary,
      ..._parseNameSynOpt(json['name_syn_opt']),
    ];
    final remedies = _parseRemedies(json['remedies']);

    return MainReport(
      caseDate: parseApiDate(json['report_date']) ?? DateTime.now(),
      languageType: parseApiLanguage(json['report_language']),
      nameSynOptions:
          nameSynOptions.isEmpty ? const [NameSynOption()] : nameSynOptions,
      businessNameSyncs: parseApiStringList(json['b_name_syn_opt']),
      physicalRemedy: remedies['physical'],
      vastuRemedy: remedies['vastu'],
      vedicRemedy: remedies['vedic'],
      favourableNumbers: parseApiString(json['favourable_number']),
      nonFavourableNumbers: parseApiString(json['non_favourable_numbers']),
      favourableDates: parseApiString(json['favourable_dates']),
      nonFavourableDates: parseApiString(json['non_favourable_dates']),
      favourableColors: parseApiString(json['color']),
      nonFavourableColors: parseApiString(json['non_favourable_color']),
      favourableAlphabets: parseApiString(json['favourable_alphabets']),
      nonFavourableAlphabets: parseApiString(json['non_favourable_alphabets']),
      emailSuggestions: parseApiString(json['suggested_e_mail']),
      mobileNumberSuggestions:
          parseApiString(json['suggested_combinations_for_mobile_number']),
      suggestedTotalForMobile:
          parseApiString(json['suggested_total_for_mobile_number']),
      suggestedHouseNumbers: parseApiString(json['suggested_house_number']),
      suggestedAccountNumber: parseApiString(json['suggested_account_number']),
      otherRemedies: parseApiString(json['other_suggested_remedies']),
      frontCoverLayout: parseApiTemplateIndex(json['report_layout']),
      borderLayout: parseApiTemplateIndex(json['report_layout_border']),
    );
  }
}

List<NameSynOption> _parseNameSynOpt(dynamic raw) {
  if (raw is! String) return const [];
  final trimmed = raw.trim();
  if (trimmed.isEmpty || trimmed == '{}' || trimmed == '[]') return const [];
  return trimmed
      .split(';')
      .map((e) => e.trim())
      .where((e) => e.isNotEmpty)
      .map((e) => NameSynOption(firstName: e))
      .toList();
}

Map<String, String?> _parseRemedies(dynamic raw) {
  if (raw is! String) return const {};
  final trimmed = raw.trim();
  if (trimmed.isEmpty || trimmed == '{}') return const {};
  final result = <String, String?>{};
  for (final part in trimmed.split(',')) {
    final seg = part.trim();
    if (seg.startsWith('Physical:')) {
      result['physical'] = seg.substring('Physical:'.length).trim();
    } else if (seg.startsWith('Vastu:')) {
      result['vastu'] = seg.substring('Vastu:'.length).trim();
    } else if (seg.startsWith('Vedic:')) {
      result['vedic'] = seg.substring('Vedic:'.length).trim();
    }
  }
  return result;
}
