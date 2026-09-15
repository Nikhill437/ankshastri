import '../models/dashboard_data.dart';

/// Data-source contract for the dashboard.
abstract class DashboardRepository {
  Future<DashboardData> getDashboard();
}

/// Fake dashboard data with an artificial delay.
class InMemoryDashboardRepository implements DashboardRepository {
  @override
  Future<DashboardData> getDashboard() async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    return const DashboardData(
      userName: 'Kiran Malve',
      insight:
          'Transform Your Life Through Numbers — the stars favour new beginnings today.',
      isPremium: false,
      calculators: [
        CalculatorKind.name,
        CalculatorKind.businessName,
        CalculatorKind.mobileNumber,
      ],
      reports: [
        ReportSummary(
          kind: ReportKind.casePaper,
          title: 'Case Paper',
          total: 2,
          thisMonth: 0,
          lastWeek: 0,
          remaining: 70,
        ),
        ReportSummary(
          kind: ReportKind.mobile,
          title: 'Mobile Reports',
          total: 0,
          thisMonth: 0,
          lastWeek: 0,
          remaining: 89,
        ),
        ReportSummary(
          kind: ReportKind.mini,
          title: 'Mini Reports',
          total: 1,
          thisMonth: 0,
          lastWeek: 0,
          remaining: 83,
        ),
        ReportSummary(
          kind: ReportKind.main,
          title: 'Main Reports',
          total: 3,
          thisMonth: 0,
          lastWeek: 0,
          remaining: 71,
        ),
      ],
    );
  }
}
