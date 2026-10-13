import '../core/base_view_model.dart';
import '../data/models/generated_report.dart';
import '../data/models/main_report.dart';
import '../data/repositories/report_repository.dart';

/// ViewModel for the Main Report creation form (Generate Reports › Main Report)
/// — the platform's most detailed report.
class MainReportFormViewModel extends BaseViewModel {
  MainReportFormViewModel({required this.repository, this.editId});

  final ReportRepository repository;

  /// The existing report's id when editing, else `null` (creating new).
  final String? editId;
  bool get isEditing => editId != null;

  bool _loaded = false;
  /// `true` once an existing report's data has finished loading — or
  /// immediately when creating new (nothing to load).
  bool get isLoaded => !isEditing || _loaded;

  static const frontCoverOptions = 6;
  static const borderOptions = 6;

  // --- Option lists -----------------------------------------------------
  static const casePapers = ['CP-1024', 'CP-1025', 'CP-1031', 'CP-1042'];
  static const physicalRemedies = [
    'Rudraksha',
    'Gemstone',
    'Yantra',
    'Crystal healing',
    'Pyramid',
  ];
  static const vastuRemedies = [
    'Entrance correction',
    'Mirror placement',
    'Colour zoning',
    'Water element shift',
  ];
  static const vedicRemedies = [
    'Mantra japa',
    'Graha shanti',
    'Daan',
    'Vrat',
  ];
  static const colors = [
    'Red', 'Orange', 'Yellow', 'Green', 'Blue', 'Indigo', 'Violet',
    'White', 'Gold', 'Silver', 'Maroon', 'Pink', 'Brown', 'Grey',
  ];
  static final dates =
      List<String>.generate(31, (i) => '${i + 1}');
  static final alphabets = List<String>.generate(
      26, (i) => String.fromCharCode(65 + i));

  // --- Case Paper ------------------------------------------------------
  DateTime caseDate = DateTime.now();
  String? linkedCasePaper;
  Language? languageType;

  // --- Name Syn Options ----------------------------------------------
  final List<NameSynOption> nameSynOptions = [const NameSynOption()];

  // --- Business ------------------------------------------------------
  final List<String> businessNameSyncs = [''];

  // --- Remedies ------------------------------------------------------
  String? physicalRemedy;
  String? vastuRemedy;
  String? vedicRemedy;

  // --- Numbers ------------------------------------------------------
  String favourableNumbers = '';
  String nonFavourableNumbers = '';

  // --- Dates ------------------------------------------------------
  String? favourableDates;
  String? nonFavourableDates;

  // --- Colors ------------------------------------------------------
  String? favourableColors;
  String? nonFavourableColors;

  // --- Alphabets --------------------------------------------------
  String? favourableAlphabets;
  String? nonFavourableAlphabets;

  // --- Suggestions ----------------------------------------------
  String emailSuggestions = '';
  String mobileNumberSuggestions = '';
  String suggestedTotalForMobile = '';
  String suggestedHouseNumbers = '';
  String suggestedAccountNumber = '';
  String otherRemedies = '';

  // --- Templates ------------------------------------------------
  int frontCoverLayout = 0;
  int borderLayout = 0;

  GeneratedReport? _created;
  GeneratedReport? get created => _created;

  // --- Mutations -----------------------------------------------------
  void setCaseDate(DateTime v) => _set(() => caseDate = v);
  void setLinkedCasePaper(String? v) => _set(() => linkedCasePaper = v);
  void setLanguageType(Language? v) => _set(() => languageType = v);

  void setNameSyn(int i,
          {String? firstName, String? middleName, String? surname}) =>
      _touch(() => nameSynOptions[i] = nameSynOptions[i].copyWith(
            firstName: firstName,
            middleName: middleName,
            surname: surname,
          ));
  void addNameSyn() => _set(() => nameSynOptions.add(const NameSynOption()));
  void removeNameSyn(int i) => _set(() {
        nameSynOptions.removeAt(i);
        if (nameSynOptions.isEmpty) {
          nameSynOptions.add(const NameSynOption());
        }
      });

  void setBusinessNameSync(int i, String v) =>
      _touch(() => businessNameSyncs[i] = v);
  void addBusinessNameSync() => _set(() => businessNameSyncs.add(''));
  void removeBusinessNameSync(int i) => _set(() {
        businessNameSyncs.removeAt(i);
        if (businessNameSyncs.isEmpty) businessNameSyncs.add('');
      });

  void setPhysicalRemedy(String? v) => _set(() => physicalRemedy = v);
  void setVastuRemedy(String? v) => _set(() => vastuRemedy = v);
  void setVedicRemedy(String? v) => _set(() => vedicRemedy = v);

  void setFavourableNumbers(String v) => _touch(() => favourableNumbers = v);
  void setNonFavourableNumbers(String v) =>
      _touch(() => nonFavourableNumbers = v);

  void setFavourableDates(String? v) => _set(() => favourableDates = v);
  void setNonFavourableDates(String? v) => _set(() => nonFavourableDates = v);
  void setFavourableColors(String? v) => _set(() => favourableColors = v);
  void setNonFavourableColors(String? v) => _set(() => nonFavourableColors = v);
  void setFavourableAlphabets(String? v) => _set(() => favourableAlphabets = v);
  void setNonFavourableAlphabets(String? v) =>
      _set(() => nonFavourableAlphabets = v);

  void setEmailSuggestions(String v) => _touch(() => emailSuggestions = v);
  void setMobileNumberSuggestions(String v) =>
      _touch(() => mobileNumberSuggestions = v);
  void setSuggestedTotalForMobile(String v) =>
      _touch(() => suggestedTotalForMobile = v);
  void setSuggestedHouseNumbers(String v) =>
      _touch(() => suggestedHouseNumbers = v);
  void setSuggestedAccountNumber(String v) =>
      _touch(() => suggestedAccountNumber = v);
  void setOtherRemedies(String v) => _touch(() => otherRemedies = v);

  void setFrontCoverLayout(int i) => _set(() => frontCoverLayout = i);
  void setBorderLayout(int i) => _set(() => borderLayout = i);

  void _touch(void Function() mutate) {
    mutate();
    if (hasError) setIdle();
  }

  void _set(void Function() mutate) {
    mutate();
    if (hasError) {
      setIdle();
    } else {
      notifyListeners();
    }
  }

  String? get validationError {
    final first = nameSynOptions.firstWhere(
      (o) => !o.isBlank,
      orElse: () => const NameSynOption(),
    );
    if (first.firstName.trim().isEmpty) {
      return 'Name Syn Option 1 needs a first name.';
    }
    if (first.surname.trim().isEmpty) {
      return 'Name Syn Option 1 needs a surname.';
    }
    return null;
  }

  MainReport _compose() {
    String? clean(String v) => v.trim().isEmpty ? null : v.trim();
    List<String> cleanList(List<String> src) =>
        src.map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    return MainReport(
      caseDate: caseDate,
      linkedCasePaper: linkedCasePaper,
      languageType: languageType,
      nameSynOptions: nameSynOptions.where((o) => !o.isBlank).toList(),
      businessNameSyncs: cleanList(businessNameSyncs),
      physicalRemedy: physicalRemedy,
      vastuRemedy: vastuRemedy,
      vedicRemedy: vedicRemedy,
      favourableNumbers: clean(favourableNumbers),
      nonFavourableNumbers: clean(nonFavourableNumbers),
      favourableDates: favourableDates,
      nonFavourableDates: nonFavourableDates,
      favourableColors: favourableColors,
      nonFavourableColors: nonFavourableColors,
      favourableAlphabets: favourableAlphabets,
      nonFavourableAlphabets: nonFavourableAlphabets,
      emailSuggestions: clean(emailSuggestions),
      mobileNumberSuggestions: clean(mobileNumberSuggestions),
      suggestedTotalForMobile: clean(suggestedTotalForMobile),
      suggestedHouseNumbers: clean(suggestedHouseNumbers),
      suggestedAccountNumber: clean(suggestedAccountNumber),
      otherRemedies: clean(otherRemedies),
      frontCoverLayout: frontCoverLayout,
      borderLayout: borderLayout,
    );
  }

  /// Loads an existing report's data to prefill the form. No-op when
  /// creating new ([editId] is `null`).
  ///
  /// `name_syn_opt`/`b_name_syn_opt`/`remedies` aren't stored in a fully
  /// structured way server-side (see [MainReport.fromApiJson]), so only the
  /// primary Name Syn Option and the simple fields are guaranteed to come
  /// back intact.
  Future<void> loadForEdit() async {
    if (editId == null) return;
    setBusy();
    try {
      final paper = await repository.fetchMainReportForEdit(editId!);
      caseDate = paper.caseDate;
      linkedCasePaper = paper.linkedCasePaper;
      languageType = paper.languageType;
      nameSynOptions
        ..clear()
        ..addAll(paper.nameSynOptions.isEmpty
            ? [const NameSynOption()]
            : paper.nameSynOptions);
      businessNameSyncs
        ..clear()
        ..addAll(paper.businessNameSyncs.isEmpty
            ? ['']
            : paper.businessNameSyncs);
      physicalRemedy = paper.physicalRemedy;
      vastuRemedy = paper.vastuRemedy;
      vedicRemedy = paper.vedicRemedy;
      favourableNumbers = paper.favourableNumbers ?? '';
      nonFavourableNumbers = paper.nonFavourableNumbers ?? '';
      favourableDates = paper.favourableDates;
      nonFavourableDates = paper.nonFavourableDates;
      favourableColors = paper.favourableColors;
      nonFavourableColors = paper.nonFavourableColors;
      favourableAlphabets = paper.favourableAlphabets;
      nonFavourableAlphabets = paper.nonFavourableAlphabets;
      emailSuggestions = paper.emailSuggestions ?? '';
      mobileNumberSuggestions = paper.mobileNumberSuggestions ?? '';
      suggestedTotalForMobile = paper.suggestedTotalForMobile ?? '';
      suggestedHouseNumbers = paper.suggestedHouseNumbers ?? '';
      suggestedAccountNumber = paper.suggestedAccountNumber ?? '';
      otherRemedies = paper.otherRemedies ?? '';
      frontCoverLayout = paper.frontCoverLayout;
      borderLayout = paper.borderLayout;
      _loaded = true;
      setSuccess();
    } catch (e) {
      setError(e);
    }
  }

  Future<bool> save() async {
    final error = validationError;
    if (error != null) {
      setError(error);
      return false;
    }
    setBusy();
    try {
      _created = isEditing
          ? await repository.updateMainReport(editId!, _compose())
          : await repository.createMainReport(_compose());
      setSuccess();
      return true;
    } catch (e) {
      setError(e);
      return false;
    }
  }
}
