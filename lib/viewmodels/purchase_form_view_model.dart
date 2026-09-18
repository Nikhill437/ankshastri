import '../core/base_view_model.dart';
import '../data/models/app_user.dart';
import '../data/models/purchase_record.dart';
import '../data/repositories/purchase_repository.dart';
import '../data/repositories/user_repository.dart';

/// ViewModel for the New Report Purchase form (Modules › Purchase › Add).
class PurchaseFormViewModel extends BaseViewModel {
  PurchaseFormViewModel({
    required this.purchaseRepository,
    required this.userRepository,
  });

  final PurchaseRepository purchaseRepository;
  final UserRepository userRepository;

  DateTime date = DateTime.now();
  AppUser? student;
  final List<PurchaseReportItem> items = [];

  List<AppUser> _students = const [];
  bool _isLoadingStudents = false;
  String? _studentsError;

  List<AppUser> get students => _students;
  bool get isLoadingStudents => _isLoadingStudents;
  String? get studentsError => _studentsError;

  PurchaseRecord? _created;
  PurchaseRecord? get created => _created;

  /// Loads the student/user list for the "Select Student" dropdown, reusing
  /// the same [UserRepository] as the User List screen.
  Future<void> loadStudents() async {
    _isLoadingStudents = true;
    _studentsError = null;
    notifyListeners();
    try {
      final result = await userRepository.getUsers(page: 1, limit: 100);
      _students = result.items;
    } catch (e) {
      _studentsError = e is Exception ? '$e' : e.toString();
    } finally {
      _isLoadingStudents = false;
      notifyListeners();
    }
  }

  void setDate(DateTime value) => _touch(() => date = value);
  void setStudent(AppUser? value) => _touch(() => student = value);

  void addItem(PurchaseReportItem item) => _touch(() => items.add(item));
  void updateItem(int index, PurchaseReportItem item) =>
      _touch(() => items[index] = item);
  void removeItem(int index) => _touch(() => items.removeAt(index));

  void _touch(void Function() mutate) {
    mutate();
    if (hasError) {
      setIdle();
    } else {
      notifyListeners();
    }
  }

  String? get validationError {
    if (student == null) return 'Select a student.';
    if (items.isEmpty) return 'Add at least one report.';
    return null;
  }

  /// Saves the purchase and its report items through the existing
  /// [PurchaseRepository]; the auto-generated, unique purchase number is
  /// assigned there, same as the previous bottom-sheet flow.
  Future<bool> save() async {
    final error = validationError;
    if (error != null) {
      setError(error);
      return false;
    }
    final userId = int.tryParse(student!.id);
    if (userId == null) {
      setError('Selected student has an invalid id.');
      return false;
    }
    setBusy();
    try {
      _created = await purchaseRepository.createPurchase(
        userId: userId,
        studentName: student!.name,
        date: date,
        items: List.of(items),
      );
      setSuccess();
      return true;
    } catch (e) {
      setError(e);
      return false;
    }
  }
}
