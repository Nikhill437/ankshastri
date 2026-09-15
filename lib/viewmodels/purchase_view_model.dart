import '../core/base_view_model.dart';
import '../data/models/purchase_record.dart';
import '../data/repositories/purchase_repository.dart';

/// ViewModel for the Report Purchase list (Modules › Purchase).
class PurchaseViewModel extends BaseViewModel {
  PurchaseViewModel({required this.repository});

  final PurchaseRepository repository;

  List<PurchaseRecord> _purchases = const [];
  bool _isCreating = false;
  String? _createError;

  List<PurchaseRecord> get purchases => _purchases;
  bool get isCreating => _isCreating;
  String? get createError => _createError;

  int get count => _purchases.length;
  bool get isEmptyResult => isSuccess && _purchases.isEmpty;

  Future<void> load() async {
    setBusy();
    try {
      _purchases = await repository.getPurchases();
      setSuccess();
    } catch (e) {
      setError(e);
    }
  }

  Future<void> refresh() => load();

  /// Creates a purchase and prepends it. Returns `null` on failure (the View
  /// shows [createError]); the existing list stays visible.
  Future<PurchaseRecord?> createPurchase({
    required int userId,
    String? studentName,
  }) async {
    _isCreating = true;
    _createError = null;
    notifyListeners();
    try {
      final record = await repository.createPurchase(
        userId: userId,
        studentName: studentName,
      );
      _purchases = [record, ..._purchases];
      return record;
    } catch (e) {
      _createError = e is Exception ? '$e' : e.toString();
      return null;
    } finally {
      _isCreating = false;
      notifyListeners();
    }
  }
}
