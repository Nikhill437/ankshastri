import '../core/base_view_model.dart';
import '../data/models/generated_report.dart';
import '../data/models/mobile_report.dart';
import '../data/repositories/report_repository.dart';

/// ViewModel for the Mobile Report creation form
/// (Generate Reports › Mobile Report).
class MobileReportFormViewModel extends BaseViewModel {
  MobileReportFormViewModel({required this.repository});

  final ReportRepository repository;

  /// Number of template options offered in each gallery.
  static const frontCoverOptions = 6;
  static const borderOptions = 6;

  // --- Basic Information ------------------------------------------------
  String name = '';
  String middleName = '';
  String surname = '';

  // --- Mobile Numbers -----------------------------------------------
  final List<String> mobileNumbers = [''];

  // --- Templates -------------------------------------------------
  int frontCoverLayout = 0;
  int borderLayout = 0;

  GeneratedReport? _created;
  GeneratedReport? get created => _created;

  void setName(String v) => _touch(() => name = v);
  void setMiddleName(String v) => _touch(() => middleName = v);
  void setSurname(String v) => _touch(() => surname = v);
  void setMobileNumber(int i, String v) => _touch(() => mobileNumbers[i] = v);

  void addMobileNumber() => _set(() => mobileNumbers.add(''));
  void removeMobileNumber(int i) => _set(() {
        mobileNumbers.removeAt(i);
        if (mobileNumbers.isEmpty) mobileNumbers.add('');
      });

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

  List<String> get _cleanMobileNumbers =>
      mobileNumbers.map((m) => m.trim()).where((m) => m.isNotEmpty).toList();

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
    if (_cleanMobileNumbers.isEmpty) {
      return 'Add at least one mobile number.';
    }
    for (final mobile in _cleanMobileNumbers) {
      if (!_tenDigitMobile.hasMatch(mobile)) {
        return 'Enter a valid 10 digit mobile number.';
      }
    }
    return null;
  }

  MobileReport _compose() => MobileReport(
        name: name.trim(),
        middleName: middleName.trim().isEmpty ? null : middleName.trim(),
        surname: surname.trim(),
        mobileNumbers: _cleanMobileNumbers,
        frontCoverLayout: frontCoverLayout,
        borderLayout: borderLayout,
      );

  Future<bool> save() async {
    final error = validationError;
    if (error != null) {
      setError(error);
      return false;
    }
    setBusy();
    try {
      _created = await repository.createMobileReport(_compose());
      setSuccess();
      return true;
    } catch (e) {
      setError(e);
      return false;
    }
  }
}
