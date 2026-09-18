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

  int _page = 0;
  bool _hasMore = true;
  bool _isLoadingMore = false;
  int _totalRecords = 0;

  List<PurchaseRecord> get purchases => _purchases;
  bool get isCreating => _isCreating;
  String? get createError => _createError;
  bool get isLoadingMore => _isLoadingMore;
  bool get hasMore => _hasMore;

  /// Total records reported by the API (not just what's been loaded so far).
  int get count => _totalRecords;
  bool get isEmptyResult => isSuccess && _purchases.isEmpty;

  Future<void> load() async {
    setBusy();
    try {
      const requestedPage = 1;
      final result = await repository.getPurchases(page: requestedPage);
      _purchases = result.items;
      // Track the page *we asked for*, not the server's echoed `currentPage`
      // — a backend that ignores/misreports that field would otherwise reset
      // our counter to the same value every time and pagination would never
      // advance past page 2.
      _page = requestedPage;
      _hasMore = requestedPage < result.totalPages;
      _totalRecords = result.totalRecords;
      setSuccess();
    } catch (e) {
      setError(e);
    }
  }

  Future<void> refresh() => load();

  /// Fetches the next page and appends it, for infinite scroll. A no-op while
  /// already loading or once the API says there's nothing left.
  Future<void> loadMore() async {
    if (_isLoadingMore || !_hasMore || !isSuccess) return;
    _isLoadingMore = true;
    notifyListeners();
    final requestedPage = _page + 1;
    try {
      final result = await repository.getPurchases(page: requestedPage);
      _purchases = [..._purchases, ...result.items];
      _page = requestedPage;
      _hasMore = requestedPage < result.totalPages;
      _totalRecords = result.totalRecords;
    } catch (_) {
      // Keep the already-loaded page visible; the user can scroll to retry.
    } finally {
      _isLoadingMore = false;
      notifyListeners();
    }
  }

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
      _totalRecords++;
      return record;
    } catch (e) {
      _createError = e is Exception ? '$e' : e.toString();
      return null;
    } finally {
      _isCreating = false;
      notifyListeners();
    }
  }

  /// Prepends a purchase that [PurchaseFormScreen] already created and
  /// persisted through the shared repository.
  void applyCreatedPurchase(PurchaseRecord record) {
    _purchases = [record, ..._purchases];
    _totalRecords++;
    notifyListeners();
  }
}
