import '../core/base_view_model.dart';
import '../data/models/generated_report.dart';
import '../data/models/mini_report.dart';
import '../data/repositories/report_repository.dart';

/// ViewModel for the Mini Report creation form (Generate Reports › Mini Report).
/// This is the combined form: basic info, challenges, business names, mobile
/// numbers and templates.
class MiniReportFormViewModel extends BaseViewModel {
  MiniReportFormViewModel({required this.repository, this.editId});

  final ReportRepository repository;

  /// The existing report's id when editing, else `null` (creating new).
  final String? editId;
  bool get isEditing => editId != null;

  bool _loaded = false;
  /// `true` once an existing report's data has finished loading — or
  /// immediately when creating new (nothing to load).
  bool get isLoaded => !isEditing || _loaded;

  // --- Basic Information ------------------------------------------------
  String name = '';
  String middleName = '';
  String surname = '';
  String nickname1 = '';
  String nickname2 = '';
  Gender? gender;
  Language? languageType;
  DateTime? dateOfBirth;

  // --- Repeatable groups --------------------------------------------
  final List<String> challenges = [''];
  final List<String> businessNames = [''];
  final List<String> mobileNumbers = [''];

  // --- Templates -------------------------------------------------
  int frontCoverLayout = 0;
  int borderLayout = 0;

  GeneratedReport? _created;
  GeneratedReport? get created => _created;

  (int, int, int)? get numerology => dateOfBirth == null
      ? null
      : MiniReport(
          name: name,
          surname: surname,
          dateOfBirth: dateOfBirth!,
          gender: gender,
        ).numerology;

  void setName(String v) => _touch(() => name = v);
  void setMiddleName(String v) => _touch(() => middleName = v);
  void setSurname(String v) => _touch(() => surname = v);
  void setNickname1(String v) => _touch(() => nickname1 = v);
  void setNickname2(String v) => _touch(() => nickname2 = v);

  void setGender(Gender? v) => _set(() => gender = v);
  void setLanguageType(Language? v) => _set(() => languageType = v);
  void setDateOfBirth(DateTime v) => _set(() => dateOfBirth = v);

  void setChallenge(int i, String v) => _touch(() => challenges[i] = v);
  void setBusinessName(int i, String v) => _touch(() => businessNames[i] = v);
  void setMobileNumber(int i, String v) => _touch(() => mobileNumbers[i] = v);

  void addChallenge() =>
      _set(() => challenges.length < 5 ? challenges.add('') : null);
  void addBusinessName() =>
      _set(() => businessNames.length < 5 ? businessNames.add('') : null);
  void addMobileNumber() =>
      _set(() => mobileNumbers.length < 5 ? mobileNumbers.add('') : null);

  void removeChallenge(int i) => _set(() {
        challenges.removeAt(i);
        if (challenges.isEmpty) challenges.add('');
      });
  void removeBusinessName(int i) => _set(() {
        businessNames.removeAt(i);
        if (businessNames.isEmpty) businessNames.add('');
      });
  void removeMobileNumber(int i) => _set(() {
        mobileNumbers.removeAt(i);
        if (mobileNumbers.isEmpty) mobileNumbers.add('');
      });

  void setFrontCoverLayout(int i) => _set(() => frontCoverLayout = i);
  void setBorderLayout(int i) => _set(() => borderLayout = i);

  /// Live-updates derived display (e.g. the Chaldean name-number badge) on
  /// every keystroke, same as [_set] — text fields don't get a cheaper path
  /// because their badges must react without delay.
  void _touch(void Function() mutate) => _set(mutate);

  void _set(void Function() mutate) {
    mutate();
    if (hasError) {
      setIdle();
    } else {
      notifyListeners();
    }
  }

  List<String> _clean(List<String> src) =>
      src.map((e) => e.trim()).where((e) => e.isNotEmpty).toList();

  static final RegExp _lettersOnly = RegExp(r'^[A-Za-z\s]+$');
  static final RegExp _tenDigitMobile = RegExp(r'^\d{10}$');

  String? get validationError {
    if (name.trim().isEmpty) return 'Name is required.';
    if (!_lettersOnly.hasMatch(name.trim())) {
      return 'Name must contain only alphabets.';
    }
    if (surname.trim().isEmpty) return 'Surname is required.';
    if (!_lettersOnly.hasMatch(surname.trim())) {
      return 'Surname must contain only alphabets.';
    }
    if (middleName.trim().isNotEmpty &&
        !_lettersOnly.hasMatch(middleName.trim())) {
      return 'Middle name must contain only alphabets.';
    }
    if (nickname1.trim().isNotEmpty &&
        !_lettersOnly.hasMatch(nickname1.trim())) {
      return 'Nickname 1 must contain only alphabets.';
    }
    if (nickname2.trim().isNotEmpty &&
        !_lettersOnly.hasMatch(nickname2.trim())) {
      return 'Nickname 2 must contain only alphabets.';
    }
    if (dateOfBirth == null) return 'Date of birth is required.';
    if (gender == null) return 'Gender is required.';
    if (!isEditing && languageType == null) return 'Language is required.';
    if (_clean(challenges).isEmpty) return 'Add at least one challenge.';
    for (final mobile in mobileNumbers) {
      final trimmed = mobile.trim();
      if (trimmed.isNotEmpty && !_tenDigitMobile.hasMatch(trimmed)) {
        return 'Enter a valid 10 digit mobile number.';
      }
    }
    return null;
  }

  /// Which field [validationError] is currently about — mirrors its checks
  /// in the same order, so the screen can show the message under that field
  /// and scroll to it, instead of in a banner above the Save button.
  String? get erroredField {
    if (name.trim().isEmpty) return 'name';
    if (!_lettersOnly.hasMatch(name.trim())) return 'name';
    if (surname.trim().isEmpty) return 'surname';
    if (!_lettersOnly.hasMatch(surname.trim())) return 'surname';
    if (middleName.trim().isNotEmpty &&
        !_lettersOnly.hasMatch(middleName.trim())) {
      return 'middleName';
    }
    if (nickname1.trim().isNotEmpty &&
        !_lettersOnly.hasMatch(nickname1.trim())) {
      return 'nickname1';
    }
    if (nickname2.trim().isNotEmpty &&
        !_lettersOnly.hasMatch(nickname2.trim())) {
      return 'nickname2';
    }
    if (dateOfBirth == null) return 'dateOfBirth';
    if (gender == null) return 'gender';
    if (!isEditing && languageType == null) return 'language';
    if (_clean(challenges).isEmpty) return 'challenges';
    for (final mobile in mobileNumbers) {
      final trimmed = mobile.trim();
      if (trimmed.isNotEmpty && !_tenDigitMobile.hasMatch(trimmed)) {
        return 'mobileNumbers';
      }
    }
    return null;
  }

  MiniReport _compose() {
    String? clean(String v) => v.trim().isEmpty ? null : v.trim();
    return MiniReport(
      name: name.trim(),
      middleName: clean(middleName),
      surname: surname.trim(),
      nickname1: clean(nickname1),
      nickname2: clean(nickname2),
      gender: gender,
      languageType: languageType,
      dateOfBirth: dateOfBirth!,
      challenges: _clean(challenges),
      businessNames: _clean(businessNames),
      mobileNumbers: _clean(mobileNumbers),
      frontCoverLayout: frontCoverLayout,
      borderLayout: borderLayout,
    );
  }

  /// Loads an existing report's data to prefill the form. No-op when
  /// creating new ([editId] is `null`).
  Future<void> loadForEdit() async {
    if (editId == null) return;
    setBusy();
    try {
      final paper = await repository.fetchMiniReportForEdit(editId!);
      name = paper.name;
      middleName = paper.middleName ?? '';
      surname = paper.surname;
      nickname1 = paper.nickname1 ?? '';
      nickname2 = paper.nickname2 ?? '';
      gender = paper.gender;
      languageType = paper.languageType;
      dateOfBirth = paper.dateOfBirth;
      challenges
        ..clear()
        ..addAll(paper.challenges.isEmpty ? [''] : paper.challenges);
      businessNames
        ..clear()
        ..addAll(paper.businessNames.isEmpty ? [''] : paper.businessNames);
      mobileNumbers
        ..clear()
        ..addAll(paper.mobileNumbers.isEmpty ? [''] : paper.mobileNumbers);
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
          ? await repository.updateMiniReport(editId!, _compose())
          : await repository.createMiniReport(_compose());
      setSuccess();
      return true;
    } catch (e) {
      setError(e);
      return false;
    }
  }
}
