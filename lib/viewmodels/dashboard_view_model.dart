import '../core/base_view_model.dart';
import '../data/models/dashboard_data.dart';
import '../data/repositories/dashboard_repository.dart';

/// ViewModel for the Dashboard screen.
class DashboardViewModel extends BaseViewModel {
  DashboardViewModel({required this.repository});

  final DashboardRepository repository;

  DashboardData? _data;
  DashboardData? get data => _data;

  String get userName => _data?.userName ?? '';
  String get insight => _data?.insight ?? '';
  bool get isPremium => _data?.isPremium ?? false;
  List<ReportSummary> get reports => _data?.reports ?? const [];
  List<CalculatorKind> get calculators => _data?.calculators ?? const [];
  AllReportsSummary? get allReports => _data?.allReports;

  String get initials {
    final parts = userName
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  Future<void> load() async {
    setBusy();
    try {
      _data = await repository.getDashboard();
      setSuccess();
    } catch (e) {
      setError(e);
    }
  }

  Future<void> refresh() => load();
}
