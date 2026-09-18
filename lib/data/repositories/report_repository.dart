import 'package:dio/dio.dart';

import '../../core/network/api_config.dart';
import '../models/case_paper.dart';
import '../models/generated_report.dart';
import '../models/main_report.dart';
import '../models/mini_report.dart';
import '../models/mobile_report.dart';
import '../models/paged_result.dart';

/// Data-source contract for the Generate Reports module.
abstract class ReportRepository {
  Future<PagedResult<GeneratedReport>> getReports({int page = 1, int limit = 20});

  Future<GeneratedReport> generate({
    required ReportKind kind,
    required String clientName,
  });

  /// Creates a Case Paper report from its full input form.
  Future<GeneratedReport> createCasePaper(CasePaper paper);

  /// Creates a Mobile Report from its full input form.
  Future<GeneratedReport> createMobileReport(MobileReport report);

  /// Creates a Mini Report from its full input form.
  Future<GeneratedReport> createMiniReport(MiniReport report);

  /// Creates a Main Report from its full input form.
  Future<GeneratedReport> createMainReport(MainReport report);
}

/// Fake report store with an artificial delay. `generate` prepends a new report.
class InMemoryReportRepository implements ReportRepository {
  final List<GeneratedReport> _reports = List<GeneratedReport>.of(_seed);
  int _counter = 0;

  @override
  Future<PagedResult<GeneratedReport>> getReports({
    int page = 1,
    int limit = 20,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    return PagedResult(
      items: List<GeneratedReport>.unmodifiable(_reports),
      page: 1,
      totalPages: 1,
      totalRecords: _reports.length,
    );
  }

  @override
  Future<GeneratedReport> generate({
    required ReportKind kind,
    required String clientName,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (clientName.trim().isEmpty) {
      throw Exception('Client name is required.');
    }
    _counter++;
    final report = GeneratedReport(
      id: 'gen-${DateTime.now().millisecondsSinceEpoch}-$_counter',
      kind: kind,
      clientName: clientName.trim(),
      createdOn: DateTime.now(),
      status: ReportStatus.ready,
      pages: 6 + kind.index * 4,
    );
    _reports.insert(0, report);
    return report;
  }

  @override
  Future<GeneratedReport> createCasePaper(CasePaper paper) async {
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (paper.name.trim().isEmpty || paper.surname.trim().isEmpty) {
      throw Exception('Name and surname are required.');
    }
    _counter++;
    final report = GeneratedReport(
      id: 'cp-${DateTime.now().millisecondsSinceEpoch}-$_counter',
      kind: ReportKind.casePaper,
      clientName: paper.fullName,
      createdOn: DateTime.now(),
      status: ReportStatus.ready,
      pages: 6 +
          paper.challenges.where((c) => c.trim().isNotEmpty).length +
          paper.businessNames.where((b) => b.trim().isNotEmpty).length,
    );
    _reports.insert(0, report);
    return report;
  }

  @override
  Future<GeneratedReport> createMainReport(MainReport paper) async {
    await Future<void>.delayed(const Duration(milliseconds: 900));
    final firstOption = paper.nameSynOptions.firstWhere(
      (o) => !o.isBlank,
      orElse: () => const NameSynOption(),
    );
    if (firstOption.firstName.trim().isEmpty ||
        firstOption.surname.trim().isEmpty) {
      throw Exception('The first Name Syn Option needs a first name and surname.');
    }
    _counter++;
    final report = GeneratedReport(
      id: 'mx-${DateTime.now().millisecondsSinceEpoch}-$_counter',
      kind: ReportKind.main,
      clientName: paper.clientName,
      createdOn: DateTime.now(),
      status: ReportStatus.ready,
      pages: 20 +
          paper.nameSynOptions.where((o) => !o.isBlank).length * 2 +
          paper.businessNameSyncs.where((b) => b.trim().isNotEmpty).length,
    );
    _reports.insert(0, report);
    return report;
  }

  @override
  Future<GeneratedReport> createMiniReport(MiniReport paper) async {
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (paper.name.trim().isEmpty || paper.surname.trim().isEmpty) {
      throw Exception('Name and surname are required.');
    }
    if (paper.challenges.where((c) => c.trim().isNotEmpty).isEmpty) {
      throw Exception('Add at least one challenge.');
    }
    _counter++;
    final report = GeneratedReport(
      id: 'mn-${DateTime.now().millisecondsSinceEpoch}-$_counter',
      kind: ReportKind.mini,
      clientName: paper.fullName,
      createdOn: DateTime.now(),
      status: ReportStatus.ready,
      pages: 8 +
          paper.challenges.where((c) => c.trim().isNotEmpty).length +
          paper.businessNames.where((b) => b.trim().isNotEmpty).length,
    );
    _reports.insert(0, report);
    return report;
  }

  @override
  Future<GeneratedReport> createMobileReport(MobileReport paper) async {
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (paper.name.trim().isEmpty || paper.surname.trim().isEmpty) {
      throw Exception('Name and surname are required.');
    }
    if (paper.mobileNumbers.where((m) => m.trim().isNotEmpty).isEmpty) {
      throw Exception('Add at least one mobile number.');
    }
    _counter++;
    final report = GeneratedReport(
      id: 'mr-${DateTime.now().millisecondsSinceEpoch}-$_counter',
      kind: ReportKind.mobile,
      clientName: paper.fullName,
      createdOn: DateTime.now(),
      status: ReportStatus.ready,
      pages: 4 + paper.mobileNumbers.where((m) => m.trim().isNotEmpty).length,
    );
    _reports.insert(0, report);
    return report;
  }

  static final List<GeneratedReport> _seed = [
    GeneratedReport(
      id: 'r1',
      kind: ReportKind.main,
      clientName: 'Kiran Malve',
      createdOn: DateTime.now().subtract(const Duration(hours: 5)),
      status: ReportStatus.delivered,
      pages: 18,
    ),
    GeneratedReport(
      id: 'r2',
      kind: ReportKind.casePaper,
      clientName: 'Ananya Deshpande',
      createdOn: DateTime.now().subtract(const Duration(days: 1, hours: 2)),
      status: ReportStatus.ready,
      pages: 6,
    ),
    GeneratedReport(
      id: 'r3',
      kind: ReportKind.mini,
      clientName: 'Sahil Kapoor',
      createdOn: DateTime.now().subtract(const Duration(days: 2)),
      status: ReportStatus.ready,
      pages: 10,
    ),
    GeneratedReport(
      id: 'r4',
      kind: ReportKind.mobile,
      clientName: 'Priya Sharma',
      createdOn: DateTime.now().subtract(const Duration(days: 3, hours: 6)),
      status: ReportStatus.processing,
      pages: 8,
    ),
    GeneratedReport(
      id: 'r5',
      kind: ReportKind.main,
      clientName: 'Vikram Rao',
      createdOn: DateTime.now().subtract(const Duration(days: 6)),
      status: ReportStatus.delivered,
      pages: 22,
    ),
  ];
}

/// Talks to `/reports/list` with Dio.
///
/// The create endpoints (`generate` / `createXxxReport`) haven't been provided
/// yet, so those still delegate to an in-memory fallback — new reports made
/// through the forms are only reflected locally (via
/// [ReportListViewModel.applyNewReport]) until a real create API exists.
class ApiReportRepository implements ReportRepository {
  ApiReportRepository({required this.dio});

  final Dio dio;
  final InMemoryReportRepository _fallback = InMemoryReportRepository();

  @override
  Future<PagedResult<GeneratedReport>> getReports({
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final response = await dio.post<Map<String, dynamic>>(
        ApiConfig.reportsList,
        queryParameters: {'page': page, 'limit': limit},
      );
      final body = response.data ?? const {};
      final rows = (body['data'] as List?) ?? const [];

      final items = rows
          .cast<Map<String, dynamic>>()
          .map(GeneratedReport.fromApiJson)
          .whereType<GeneratedReport>()
          .toList();

      return PagedResult.fromApiBody(
        body: body,
        items: items,
        requestedPage: page,
        requestedLimit: limit,
      );
    } on DioException catch (e) {
      throw Exception(_messageFor(e));
    }
  }

  @override
  Future<GeneratedReport> generate({
    required ReportKind kind,
    required String clientName,
  }) =>
      _fallback.generate(kind: kind, clientName: clientName);

  @override
  Future<GeneratedReport> createCasePaper(CasePaper paper) =>
      _fallback.createCasePaper(paper);

  @override
  Future<GeneratedReport> createMobileReport(MobileReport report) =>
      _fallback.createMobileReport(report);

  @override
  Future<GeneratedReport> createMiniReport(MiniReport report) =>
      _fallback.createMiniReport(report);

  @override
  Future<GeneratedReport> createMainReport(MainReport report) =>
      _fallback.createMainReport(report);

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
        return serverMsg ?? 'Could not load reports (error $code).';
      default:
        return 'Something went wrong. Please try again.';
    }
  }
}
