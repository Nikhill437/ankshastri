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
}
