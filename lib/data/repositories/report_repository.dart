import 'dart:developer';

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

/// Talks to `/reports/list`, `/reports/case-paper`, `/reports/mini-paper`,
/// `/reports/mobile-paper` and `/reports/main-paper` with Dio.
///
/// `generate` hasn't been given a real create endpoint, so it still delegates
/// to an in-memory fallback.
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
  Future<GeneratedReport> createCasePaper(CasePaper paper) async {
    final fields = {
      'record_type': 'casepaper',
      'report_date': _formatDate(DateTime.now()),
      'first_name': paper.name,
      'last_name': paper.surname,
      'birth_date': _formatDate(paper.dateOfBirth),
      'middle_name': paper.middleName ?? '',
      'nick_name': paper.nickname1 ?? '',
      'opt_nick_name': paper.nickname2 ?? '',
      'gender': paper.gender?.name ?? '',
      'mobile_no': paper.mobileNumbers.join(', '),
      'challenges': paper.challenges.join(', '),
      'business_name': paper.businessNames.join(', '),
      'favourable_number': paper.favourableNumbers ?? '',
      'non_favourable_numbers': paper.nonFavourableNumbers ?? '',
    };
    final caseId = await _submitPaper(
      ApiConfig.createCasePaper,
      fields,
      action: 'save the case paper',
    );
    return GeneratedReport(
      id: caseId,
      kind: ReportKind.casePaper,
      clientName: paper.fullName,
      createdOn: DateTime.now(),
      status: ReportStatus.ready,
      pages: 6 + paper.challenges.length + paper.businessNames.length,
    );
  }

  @override
  Future<GeneratedReport> createMiniReport(MiniReport paper) async {
    final fields = {
      'record_type': 'mini_report',
      'report_date': _formatDate(DateTime.now()),
      'first_name': paper.name,
      'last_name': paper.surname,
      'birth_date': _formatDate(paper.dateOfBirth),
      'middle_name': paper.middleName ?? '',
      'nick_name': paper.nickname1 ?? '',
      'opt_nick_name': paper.nickname2 ?? '',
      'gender': paper.gender?.name ?? '',
      'mobile_no': paper.mobileNumbers.join(', '),
      'challenges': paper.challenges.join(', '),
      'business_name': paper.businessNames.join(', '),
      'report_layout': '${paper.frontCoverLayout}',
      'report_layout_border': '${paper.borderLayout}',
    };
    final caseId = await _submitPaper(
      ApiConfig.createMiniReport,
      fields,
      action: 'save the mini report',
    );
    return GeneratedReport(
      id: caseId,
      kind: ReportKind.mini,
      clientName: paper.fullName,
      createdOn: DateTime.now(),
      status: ReportStatus.ready,
      pages: 8 + paper.challenges.length + paper.businessNames.length,
    );
  }

  @override
  Future<GeneratedReport> createMobileReport(MobileReport paper) async {
    final fields = {
      'record_type': 'mobile_report',
      'report_date': _formatDate(DateTime.now()),
      'first_name': paper.name,
      'last_name': paper.surname,
      'middle_name': paper.middleName ?? '',
      'mobile_no': paper.mobileNumbers.join(', '),
      'report_layout': '${paper.frontCoverLayout}',
      'report_layout_border': '${paper.borderLayout}',
    };
    final caseId = await _submitPaper(
      ApiConfig.createMobileReport,
      fields,
      action: 'save the mobile report',
    );
    return GeneratedReport(
      id: caseId,
      kind: ReportKind.mobile,
      clientName: paper.fullName,
      createdOn: DateTime.now(),
      status: ReportStatus.ready,
      pages: 4 + paper.mobileNumbers.length,
    );
  }

  @override
  Future<GeneratedReport> createMainReport(MainReport paper) async {
    final primary =
        paper.nameSynOptions.isNotEmpty
            ? paper.nameSynOptions.first
            : const NameSynOption();
    final nameSynOpt = paper.nameSynOptions
        .map((o) => o.displayName)
        .where((d) => d.isNotEmpty)
        .join('; ');
    final remedies = [
      if (paper.physicalRemedy != null) 'Physical: ${paper.physicalRemedy}',
      if (paper.vastuRemedy != null) 'Vastu: ${paper.vastuRemedy}',
      if (paper.vedicRemedy != null) 'Vedic: ${paper.vedicRemedy}',
    ].join(', ');

    final fields = {
      'record_type': 'main_report',
      'report_date': _formatDate(paper.caseDate),
      'first_name': primary.firstName,
      'middle_name': primary.middleName,
      'last_name': primary.surname,
      'name_syn_opt': nameSynOpt,
      'b_name_syn_opt': paper.businessNameSyncs.join(', '),
      'remedies': remedies,
      'favourable_number': paper.favourableNumbers ?? '',
      'non_favourable_numbers': paper.nonFavourableNumbers ?? '',
      'favourable_dates': paper.favourableDates ?? '',
      'non_favourable_dates': paper.nonFavourableDates ?? '',
      'color': paper.favourableColors ?? '',
      'non_favourable_color': paper.nonFavourableColors ?? '',
      'favourable_alphabets': paper.favourableAlphabets ?? '',
      'non_favourable_alphabets': paper.nonFavourableAlphabets ?? '',
      'suggested_e_mail': paper.emailSuggestions ?? '',
      'suggested_combinations_for_mobile_number':
          paper.mobileNumberSuggestions ?? '',
      'suggested_total_for_mobile_number':
          paper.suggestedTotalForMobile ?? '',
      'suggested_house_number': paper.suggestedHouseNumbers ?? '',
      'suggested_account_number': paper.suggestedAccountNumber ?? '',
      'other_suggested_remedies': paper.otherRemedies ?? '',
      'report_layout': '${paper.frontCoverLayout}',
      'report_layout_border': '${paper.borderLayout}',
    };
    final caseId = await _submitPaper(
      ApiConfig.createMainReport,
      fields,
      action: 'save the main report',
    );
    return GeneratedReport(
      id: caseId,
      kind: ReportKind.main,
      clientName: paper.clientName,
      createdOn: DateTime.now(),
      status: ReportStatus.ready,
      pages: 20 +
          paper.nameSynOptions.length * 2 +
          paper.businessNameSyncs.length,
    );
  }

  /// Shared by the `/reports/case-paper`, `/reports/mini-paper`,
  /// `/reports/mobile-paper` and `/reports/main-paper` endpoints — they all
  /// take the same payload shape and return `{success, message, data:
  /// {case_id}}`. Returns the new `case_id` as a string, or throws with a
  /// user-facing message.
  Future<String> _submitPaper(
    String path,
    Map<String, String> fields, {
    required String action,
  }) async {
    log('$path request fields: $fields');
    try {
      final response = await dio.post<Map<String, dynamic>>(
        path,
        data: fields,
      );
      final body = response.data ?? const {};
      log('$path response body: $body');
      if (body['success'] != true) {
        throw Exception(body['message'] as String? ?? 'Could not $action.');
      }

      final caseId = (body['data'] as Map?)?['case_id'];
      return '$caseId';
    } on DioException catch (e) {
      log('$path error response body: ${e.response?.data}');
      throw Exception(_messageFor(e, action: action));
    }
  }

  String _formatDate(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  String _messageFor(DioException e, {String action = 'load reports'}) {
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
        return serverMsg ?? 'Could not $action (error $code).';
      default:
        return 'Something went wrong. Please try again.';
    }
  }
}
