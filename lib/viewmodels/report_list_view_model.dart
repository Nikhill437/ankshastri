import '../core/base_view_model.dart';
import '../data/models/generated_report.dart';
import '../data/repositories/report_repository.dart';

/// ViewModel for the Generate Reports module (Modules › Generate Reports).
class ReportListViewModel extends BaseViewModel {
  ReportListViewModel({required this.repository});

  final ReportRepository repository;

  List<GeneratedReport> _all = const [];
  ReportKind? _kindFilter;
  bool _isGenerating = false;
  String? _generateError;

  /// `null` means "all report types".
  ReportKind? get kindFilter => _kindFilter;
  bool get isGenerating => _isGenerating;
  String? get generateError => _generateError;

  int get totalCount => _all.length;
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
      _all = await repository.getReports();
      setSuccess();
    } catch (e) {
      setError(e);
    }
  }

  Future<void> refresh() => load();

  /// Prepends a report that another screen (e.g. the Case Paper form) already
  /// persisted through the shared repository.
  void applyNewReport(GeneratedReport report) {
    _all = [report, ..._all];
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
