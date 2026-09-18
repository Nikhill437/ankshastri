// Domain models for the dashboard. Deliberately UI-free — the View maps each
// ReportKind / CalculatorKind to its icon and accent colour.

enum ReportKind { casePaper, mobile, mini, main }

enum CalculatorKind { name, businessName, mobileNumber }

extension CalculatorKindLabel on CalculatorKind {
  String get label => switch (this) {
        CalculatorKind.name => 'Name',
        CalculatorKind.businessName => 'Business\nName',
        CalculatorKind.mobileNumber => 'Mobile\nNumber',
      };
}

class ReportSummary {
  const ReportSummary({
    required this.kind,
    required this.title,
    required this.total,
    required this.thisMonth,
    required this.thisWeek,
    required this.remaining,
  });

  final ReportKind kind;
  final String title;
  final int total;
  final int thisMonth;
  final int thisWeek;
  final int remaining;
}

/// Totals across every report kind, from `/dashboard/getReportsCountAdmin`.
class AllReportsSummary {
  const AllReportsSummary({
    required this.total,
    required this.thisMonth,
    required this.thisWeek,
    required this.remaining,
  });

  final int total;
  final int thisMonth;
  final int thisWeek;
  final int remaining;
}

class DashboardData {
  const DashboardData({
    required this.userName,
    required this.insight,
    required this.reports,
    required this.calculators,
    this.isPremium = false,
    this.allReports,
  });

  final String userName;
  final String insight;
  final List<ReportSummary> reports;
  final List<CalculatorKind> calculators;
  final bool isPremium;
  final AllReportsSummary? allReports;
}
