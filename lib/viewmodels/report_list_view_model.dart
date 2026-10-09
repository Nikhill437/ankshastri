import '../core/base_view_model.dart';
import '../data/models/generated_report.dart';
import '../data/repositories/report_repository.dart';

/// ViewModel for the Generate Reports module (Modules › Generate Reports).
class ReportListViewModel extends BaseViewModel {
  ReportListViewModel({required this.repository, ReportKind? initialKindFilter})
      : _kindFilter = initialKindFilter;

  final ReportRepository repository;

  List<GeneratedReport> _all = const [];
  ReportKind? _kindFilter;
  bool _isGenerating = false;
  String? _generateError;

  int _page = 0;
  bool _hasMore = true;
  bool _isLoadingMore = false;

  /// `null` means "all report types".
  ReportKind? get kindFilter => _kindFilter;
  bool get isGenerating => _isGenerating;
  String? get generateError => _generateError;
  bool get isLoadingMore => _isLoadingMore;
  bool get hasMore => _hasMore;

  /// Total records reported by the API (not just what's been loaded so far).
  int _totalRecords = 0;
  int get totalCount => _totalRecords;
  int get readyCount => _all
      .where((r) =>
          r.status == ReportStatus.ready || r.status == ReportStatus.delivered)
      .length;

  List<GeneratedReport> get reports {
    final list = (_kindFilter == null
            ? _all
            : _all.where((r) => r.kind == _kindFilter))
        .toList()
      ..sort((a, b) => b.createdOn.compareTo(a.createdOn));
    return list;
  }

  bool get isEmptyResult => isSuccess && reports.isEmpty;

  Future<void> load() async {
    setBusy();
    try {
      const requestedPage = 1;
      final result = await repository.getReports(page: requestedPage);
      _all = result.items;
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
      final result = await repository.getReports(page: requestedPage);
      final seenIds = _all.map((r) => r.id).toSet();
      final newItems =
          result.items.where((r) => seenIds.add(r.id)).toList();
      _all = [..._all, ...newItems];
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

  /// Prepends a report that another screen (e.g. the Case Paper form) already
  /// persisted through the shared repository.
  void applyNewReport(GeneratedReport report) {
    _all = [report, ..._all];
    _totalRecords++;
    notifyListeners();
  }

  void setKindFilter(ReportKind? value) {
    if (value == _kindFilter) return;
    _kindFilter = value;
    notifyListeners();
  }

  /// Generates a report and prepends it to the list. Returns `null` on failure
  /// (the View shows [generateError]); it does not flip the screen to an error
  /// state, so the existing list stays visible.
  Future<GeneratedReport?> generate({
    required ReportKind kind,
    required String clientName,
  }) async {
    _isGenerating = true;
    _generateError = null;
    notifyListeners();
    try {
      final report =
          await repository.generate(kind: kind, clientName: clientName);
      _all = [report, ..._all];
      _totalRecords++;
      return report;
    } catch (e) {
      _generateError = e is Exception ? '$e' : e.toString();
      return null;
    } finally {
      _isGenerating = false;
      notifyListeners();
    }
  }
}
