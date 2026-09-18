import 'package:dio/dio.dart';

import '../../core/network/api_config.dart';
import '../../core/storage/token_storage.dart';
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
          thisWeek: 0,
          remaining: 70,
        ),
        ReportSummary(
          kind: ReportKind.mobile,
          title: 'Mobile Reports',
          total: 0,
          thisMonth: 0,
          thisWeek: 0,
          remaining: 89,
        ),
        ReportSummary(
          kind: ReportKind.mini,
          title: 'Mini Reports',
          total: 1,
          thisMonth: 0,
          thisWeek: 0,
          remaining: 83,
        ),
        ReportSummary(
          kind: ReportKind.main,
          title: 'Main Reports',
          total: 3,
          thisMonth: 0,
          thisWeek: 0,
          remaining: 71,
        ),
      ],
    );
  }
}

/// Talks to `/dashboard/getReportsCount` (once per report kind) and
/// `/dashboard/getReportsCountAdmin` with Dio.
///
/// Each report kind uses its own inconsistent field-naming scheme in the
/// response (`totalCasePaper` vs `totalMain` vs `totalmob`, etc.) — there's no
/// shared shape to parse generically, so each is mapped explicitly below.
class ApiDashboardRepository implements DashboardRepository {
  ApiDashboardRepository({required this.dio, required this.tokenStorage});

  final Dio dio;
  final TokenStorage tokenStorage;

  @override
  Future<DashboardData> getDashboard() async {
    final List<Response<Map<String, dynamic>>> results;
    try {
      results = await Future.wait([
        _fetchCount('casepaper'),
        _fetchCount('mobile_report'),
        _fetchCount('mini_report'),
        _fetchCount('main_report'),
        dio.get<Map<String, dynamic>>(ApiConfig.dashboardReportsCountAdmin),
      ]);
    } on DioException catch (e) {
      throw Exception(_messageFor(e));
    }

    final casePaperData = _dataOf(results[0]);
    final mobileData = _dataOf(results[1]);
    final miniData = _dataOf(results[2]);
    final mainData = _dataOf(results[3]);
    final adminData = _dataOf(results[4]);

    final user = tokenStorage.readSession()?['user'];
    final userName = (user is Map && user['name'] is String)
        ? user['name'] as String
        : '';

    return DashboardData(
      userName: userName,
      insight:
          'Transform Your Life Through Numbers — the stars favour new beginnings today.',
      isPremium: false,
      calculators: const [
        CalculatorKind.name,
        CalculatorKind.businessName,
        CalculatorKind.mobileNumber,
      ],
      reports: [
        ReportSummary(
          kind: ReportKind.casePaper,
          title: 'Case Paper',
          total: _asInt(casePaperData['totalCasePaper']),
          thisMonth: _asInt(casePaperData['casePapersThisMonth']),
          thisWeek: _asInt(casePaperData['casePapersThisWeek']),
          remaining: _asInt(casePaperData['case_stock']),
        ),
        ReportSummary(
          kind: ReportKind.mobile,
          title: 'Mobile Reports',
          total: _asInt(mobileData['totalmob']),
          thisMonth: _asInt(mobileData['mobThisMonth']),
          thisWeek: _asInt(mobileData['mobThisWeek']),
          remaining: _asInt(mobileData['case_stock']),
        ),
        ReportSummary(
          kind: ReportKind.mini,
          title: 'Mini Reports',
          total: _asInt(miniData['totalMini']),
          thisMonth: _asInt(miniData['MiniThisMonth']),
          thisWeek: _asInt(miniData['MiniThisWeek']),
          remaining: _asInt(miniData['case_stock']),
        ),
        ReportSummary(
          kind: ReportKind.main,
          title: 'Main Reports',
          total: _asInt(mainData['totalMain']),
          thisMonth: _asInt(mainData['MainThisMonth']),
          thisWeek: _asInt(mainData['MainThisWeek']),
          remaining: _asInt(mainData['case_stock']),
        ),
      ],
      allReports: AllReportsSummary(
        total: _asInt(adminData['totalmob']),
        thisMonth: _asInt(adminData['mobThisMonth']),
        thisWeek: _asInt(adminData['mobThisWeek']),
        remaining: _asInt(adminData['case_stock']),
      ),
    );
  }

  Future<Response<Map<String, dynamic>>> _fetchCount(String recordType) =>
      dio.get<Map<String, dynamic>>(
        ApiConfig.dashboardReportsCount,
        queryParameters: {'record_type': recordType},
      );

  Map<String, dynamic> _dataOf(Response<Map<String, dynamic>> response) {
    final data = response.data?['data'];
    return data is Map ? data.cast<String, dynamic>() : const {};
  }

  static int _asInt(Object? value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  String _messageFor(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'The server took too long to respond. Try again.';
      case DioExceptionType.connectionError:
        return 'Could not reach the server. Check your connection.';
      case DioExceptionType.badResponse:
        final code = e.response?.statusCode;
        final serverMsg = (e.response?.data is Map)
            ? (e.response!.data['message'] as String?)
            : null;
        return serverMsg ?? 'Could not load the dashboard (error $code).';
      default:
        return 'Something went wrong. Please try again.';
    }
  }
}
