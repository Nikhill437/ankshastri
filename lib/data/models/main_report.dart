import 'dart:convert';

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
    this.physicalRemedy = const [],
    this.vastuRemedy = const [],
    this.vedicRemedy = const [],
    this.favourableNumbers = const [],
    this.nonFavourableNumbers = const [],
    this.favourableDates = const [],
    this.nonFavourableDates = const [],
    this.favourableColors = const [],
    this.nonFavourableColors = const [],
    this.favourableAlphabets = const [],
    this.nonFavourableAlphabets = const [],
    this.emailSuggestions,
    this.mobileNumberSuggestions,
    this.suggestedTotalForMobile,
    this.suggestedHouseNumbers,
    this.suggestedAccountNumber,
    this.otherRemedies,
    this.frontCoverLayout = 0,
    this.borderLayout = 0,
    this.clientFirstName,
    this.clientMiddleName,
    this.clientSurname,
    this.gender,
    this.dateOfBirth,
    this.nickname1,
    this.nickname2,
    this.challenges = const [],
    this.businessNames = const [],
    this.mobileNumbers = const [],
  });

  // Case Paper
  final DateTime caseDate;
  final String? linkedCasePaper;
  final Language? languageType;

  // Client identity, name synonyms and every other field below this point
  // are carried straight from the linked Case Paper — the Main Report form
  // itself has no editable fields for them.
  final String? clientFirstName;
  final String? clientMiddleName;
  final String? clientSurname;
  final Gender? gender;
  final DateTime? dateOfBirth;
  final String? nickname1;
  final String? nickname2;
  final List<String> challenges;
  final List<String> businessNames;
  final List<String> mobileNumbers;

  // Name Syn Options
  final List<NameSynOption> nameSynOptions;

  // Business
  final List<String> businessNameSyncs;

  // Remedies
  final List<String> physicalRemedy;
  final List<String> vastuRemedy;
  final List<String> vedicRemedy;

  // Numbers
  final List<int> favourableNumbers;
  final List<int> nonFavourableNumbers;

  // Dates
  final List<String> favourableDates;
  final List<String> nonFavourableDates;

  // Colors
  final List<String> favourableColors;
  final List<String> nonFavourableColors;

  // Alphabets
  final List<String> favourableAlphabets;
  final List<String> nonFavourableAlphabets;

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
    final fromLink =
        [clientFirstName, clientMiddleName, clientSurname]
            .where((p) => p != null && p.trim().isNotEmpty)
            .join(' ');
    if (fromLink.isNotEmpty) return fromLink;
    final first = nameSynOptions.firstWhere(
      (o) => !o.isBlank,
      orElse: () => const NameSynOption(),
    );
    return first.displayName.isEmpty ? 'Main Report' : first.displayName;
  }

  /// Parses `GET /reports/main-paper/{id}`'s `data` object (edit prefill).
  ///
  /// `first_name`/`middle_name`/`last_name` and the other passthrough fields
  /// (`gender`, `birth_date`, `nick_name`, `opt_nick_name`, `challenges`,
  /// `business_name`, `mobile_no`) hold whatever was carried from the linked
  /// Case Paper at save time — same field names as `CasePaper.fromApiJson`.
  /// `name_syn_opt`/`b_name_syn_opt` are JSON arrays of objects, and
  /// `remedies` a JSON object of `{physical, vastu, vedic}` strings.
  factory MainReport.fromApiJson(Map<String, dynamic> json) {
    final remedies = _parseRemedies(json['remedies']);

    return MainReport(
      caseDate: parseApiDate(json['report_date']) ?? DateTime.now(),
      languageType: parseApiLanguage(json['report_language']),
      clientFirstName: parseApiString(json['first_name']),
      clientMiddleName: parseApiString(json['middle_name']),
      clientSurname: parseApiString(json['last_name']),
      gender: parseApiGender(json['gender']),
      dateOfBirth: parseApiDate(json['birth_date']),
      nickname1: parseApiString(json['nick_name']),
      nickname2: parseApiString(json['opt_nick_name']),
      challenges: parseApiStringList(json['challenges']),
      businessNames: parseApiStringList(json['business_name']),
      mobileNumbers: parseApiStringList(json['mobile_no']),
      nameSynOptions: _parseNameSynOpt(json['name_syn_opt']),
      businessNameSyncs: _parseBusinessNameSyncs(json['b_name_syn_opt']),
      physicalRemedy: remedies['physical'] ?? const [],
      vastuRemedy: remedies['vastu'] ?? const [],
      vedicRemedy: remedies['vedic'] ?? const [],
      favourableNumbers: parseApiIntList(json['favourable_number']),
      nonFavourableNumbers: parseApiIntList(json['non_favourable_numbers']),
      favourableDates: parseApiStringList(json['favourable_dates']),
      nonFavourableDates: parseApiStringList(json['non_favourable_dates']),
      favourableColors: parseApiStringList(json['color']),
      nonFavourableColors: parseApiStringList(json['non_favourable_color']),
      favourableAlphabets: parseApiStringList(json['favourable_alphabets']),
      nonFavourableAlphabets:
          parseApiStringList(json['non_favourable_alphabets']),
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

/// `name_syn_opt` is a JSON array of `{firstName, middleName, lastName}`
/// objects — but the API sometimes sends that array JSON-encoded *as a
/// string* rather than as real JSON, so a string that looks like `[...]` is
/// decoded first. Tolerates the old semicolon-joined-string format too, for
/// records saved before this shape changed.
List<NameSynOption> _parseNameSynOpt(dynamic raw) {
  List<NameSynOption> fromList(List list) => list
      .whereType<Map>()
      .map((e) => NameSynOption(
            firstName: '${e['firstName'] ?? ''}'.trim(),
            middleName: '${e['middleName'] ?? ''}'.trim(),
            surname: '${e['lastName'] ?? ''}'.trim(),
          ))
      .where((o) => !o.isBlank)
      .toList();

  if (raw is List) return fromList(raw);
  if (raw is String) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty || trimmed == '{}' || trimmed == '[]') return const [];
    if (trimmed.startsWith('[')) {
      try {
        final decoded = jsonDecode(trimmed);
        if (decoded is List) return fromList(decoded);
      } catch (_) {
        // Not valid JSON after all — fall through to semicolon-splitting.
      }
    }
    return trimmed
        .split(';')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .map((e) => NameSynOption(firstName: e))
        .toList();
  }
  return const [];
}

/// `b_name_syn_opt` is a JSON array of `{name}` objects — same JSON-encoded-
/// as-a-string quirk as `name_syn_opt` above. Tolerates a plain string list
/// / comma-joined string too, for records saved before this shape changed.
List<String> _parseBusinessNameSyncs(dynamic raw) {
  List<String> fromList(List list) => list
      .map((e) => e is Map ? '${e['name'] ?? ''}' : '$e')
      .map((e) => e.trim())
      .where((e) => e.isNotEmpty)
      .toList();

  if (raw is List) return fromList(raw);
  if (raw is String) {
    final trimmed = raw.trim();
    // Unset comes back as the literal string "{}" (not "[]"), which
    // parseApiStringList doesn't treat as empty — it would otherwise fall
    // through to comma-splitting and produce a single bogus '{}' entry.
    if (trimmed == '{}') return const [];
    if (trimmed.startsWith('[')) {
      try {
        final decoded = jsonDecode(trimmed);
        if (decoded is List) return fromList(decoded);
      } catch (_) {
        // Not valid JSON after all — fall through to parseApiStringList.
      }
    }
  }
  return parseApiStringList(raw);
}

/// Parses the `remedies` field — a JSON object of `{physical, vastu, vedic}`
/// strings, each a comma-joined list of remedies — but, like `name_syn_opt`/
/// `b_name_syn_opt`, the API sometimes sends that object JSON-encoded *as a
/// string* rather than as real JSON, so a string that looks like `{...}` is
/// decoded first. Tolerates the old `"Physical: r1; r2|Vastu: ..."`
/// composite-string format too, for records saved before this shape changed.
Map<String, List<String>> _parseRemedies(dynamic raw) {
  Map<String, List<String>> fromMap(Map map) {
    List<String> items(dynamic v) => v is String
        ? v.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList()
        : const [];
    return {
      if (map['physical'] != null) 'physical': items(map['physical']),
      if (map['vastu'] != null) 'vastu': items(map['vastu']),
      if (map['vedic'] != null) 'vedic': items(map['vedic']),
    };
  }

  if (raw is Map) return fromMap(raw);
  if (raw is! String) return const {};
  final trimmed = raw.trim();
  if (trimmed.isEmpty || trimmed == '{}') return const {};
  if (trimmed.startsWith('{')) {
    try {
      final decoded = jsonDecode(trimmed);
      if (decoded is Map) return fromMap(decoded);
    } catch (_) {
      // Not valid JSON after all — fall through to the old composite format.
    }
  }

  List<String> items(String seg, String prefix) => seg
      .substring(prefix.length)
      .split(';')
      .map((e) => e.trim())
      .where((e) => e.isNotEmpty)
      .toList();

  final result = <String, List<String>>{};
  for (final part in trimmed.split('|')) {
    final seg = part.trim();
    if (seg.startsWith('Physical:')) {
      result['physical'] = items(seg, 'Physical:');
    } else if (seg.startsWith('Vastu:')) {
      result['vastu'] = items(seg, 'Vastu:');
    } else if (seg.startsWith('Vedic:')) {
      result['vedic'] = items(seg, 'Vedic:');
    }
  }
  return result;
}
