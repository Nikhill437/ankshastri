import 'dart:developer';
import 'dart:typed_data';

import 'package:dio/dio.dart';

import '../../core/network/api_config.dart';
import '../models/case_paper.dart';
import '../models/generated_report.dart';
import '../models/main_report.dart';
import '../models/mini_report.dart';
import '../models/mobile_report.dart';
import '../models/paged_result.dart';
import '../models/report_edit_json.dart';

/// Data-source contract for the Generate Reports module.
abstract class ReportRepository {
  /// Pass [caseId] to search by exact Case ID — sent to `/reports/list` as
  /// `{"filter":[{"field":"case_id","operator":"equals","value":caseId}]}`.
  Future<PagedResult<GeneratedReport>> getReports({
    int page = 1,
    int limit = 20,
    String? caseId,
  });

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

  /// Streams the generated PDF for an existing report (action=view).
  Future<Uint8List> fetchReportPdf(GeneratedReport report);

  /// Fetches an existing Case Paper's full data, to prefill the Edit form.
  Future<CasePaper> fetchCasePaperForEdit(String id);

  /// Fetches an existing Case Paper's full data via the `/summary` endpoint,
  /// to prefill Main Report's linked Case Paper fields.
  Future<CasePaper> fetchCasePaperSummary(String id);

  /// Fetches an existing Mobile Report's full data, to prefill the Edit form.
  Future<MobileReport> fetchMobileReportForEdit(String id);

  /// Fetches an existing Mini Report's full data, to prefill the Edit form.
  Future<MiniReport> fetchMiniReportForEdit(String id);

  /// Fetches an existing Main Report's full data, to prefill the Edit form.
  Future<MainReport> fetchMainReportForEdit(String id);

  /// Saves edits to an existing Case Paper.
  Future<GeneratedReport> updateCasePaper(String id, CasePaper paper);

  /// Saves edits to an existing Mobile Report.
  Future<GeneratedReport> updateMobileReport(String id, MobileReport report);

  /// Saves edits to an existing Mini Report.
  Future<GeneratedReport> updateMiniReport(String id, MiniReport report);

  /// Saves edits to an existing Main Report.
  Future<GeneratedReport> updateMainReport(String id, MainReport report);

  /// Searches existing Case Papers by name, for Main Report's "Search
  /// Casepaper" linking field.
  Future<List<CasePaperSearchResult>> searchCasePapers(String text);

  /// Deletes the underlying record for [id]. All four report kinds (Case
  /// Paper, Mobile, Mini, Main) share the same backend record — keyed by the
  /// `case_id` that doubles as [GeneratedReport.id] — so this applies no
  /// matter which kind's menu it was invoked from.
  Future<void> deleteReport(String id);
}

/// Fake report store with an artificial delay. `generate` prepends a new report.
class InMemoryReportRepository implements ReportRepository {
  final List<GeneratedReport> _reports = List<GeneratedReport>.of(_seed);
  int _counter = 0;

  @override
  Future<PagedResult<GeneratedReport>> getReports({
    int page = 1,
    int limit = 20,
    String? caseId,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    final filtered = caseId == null || caseId.trim().isEmpty
        ? _reports
        : _reports.where((r) => r.id == caseId.trim()).toList();
    return PagedResult(
      items: List<GeneratedReport>.unmodifiable(filtered),
      page: 1,
      totalPages: 1,
      totalRecords: filtered.length,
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

  @override
  Future<Uint8List> fetchReportPdf(GeneratedReport report) {
    throw Exception('Report preview isn\'t available for this report yet.');
  }

  @override
  Future<CasePaper> fetchCasePaperForEdit(String id) =>
      throw Exception('Editing needs a network connection.');

  @override
  Future<CasePaper> fetchCasePaperSummary(String id) =>
      throw Exception('This needs a network connection.');

  @override
  Future<MobileReport> fetchMobileReportForEdit(String id) =>
      throw Exception('Editing needs a network connection.');

  @override
  Future<MiniReport> fetchMiniReportForEdit(String id) =>
      throw Exception('Editing needs a network connection.');

  @override
  Future<MainReport> fetchMainReportForEdit(String id) =>
      throw Exception('Editing needs a network connection.');

  @override
  Future<GeneratedReport> updateCasePaper(String id, CasePaper paper) =>
      throw Exception('Editing needs a network connection.');

  @override
  Future<GeneratedReport> updateMobileReport(String id, MobileReport report) =>
      throw Exception('Editing needs a network connection.');

  @override
  Future<GeneratedReport> updateMiniReport(String id, MiniReport report) =>
      throw Exception('Editing needs a network connection.');

  @override
  Future<GeneratedReport> updateMainReport(String id, MainReport report) =>
      throw Exception('Editing needs a network connection.');

  @override
  Future<List<CasePaperSearchResult>> searchCasePapers(String text) =>
      throw Exception('Case paper search needs a network connection.');

  @override
  Future<void> deleteReport(String id) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    _reports.removeWhere((r) => r.id == id);
  }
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
    String? caseId,
  }) async {
    final trimmedCaseId = caseId?.trim();
    final hasFilter = trimmedCaseId != null && trimmedCaseId.isNotEmpty;
    final data = hasFilter
        ? {
            'filter': [
              {
                'field': 'case_id',
                'operator': 'equals',
                'value': trimmedCaseId,
              },
            ],
          }
        : null;
    log('${ApiConfig.reportsList} request data: $data');
    try {
      final response = await dio.post<Map<String, dynamic>>(
        ApiConfig.reportsList,
        queryParameters: {'page': page, 'limit': limit},
        data: data,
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
      'report_language': paper.languageType?.apiValue ?? '',
      'mobile_no': paper.mobileNumbers,
      'challenges': paper.challenges,
      'business_name': paper.businessNames,
      'favourable_number': paper.favourableNumbers.join(', '),
      'non_favourable_numbers': paper.nonFavourableNumbers.join(', '),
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
      'report_language': paper.languageType?.apiValue ?? '',
      'mobile_no': paper.mobileNumbers,
      'challenges': paper.challenges,
      'business_name': paper.businessNames,
      'report_layout': formatApiCoverLayout(paper.frontCoverLayout),
      'report_layout_border': formatApiBorderLayout(paper.borderLayout),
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
      'report_language': paper.languageType?.apiValue ?? '',
      'mobile_no': paper.mobileNumbers,
      'report_layout': formatApiCoverLayout(paper.frontCoverLayout),
      'report_layout_border': formatApiBorderLayout(paper.borderLayout),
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
    final fields = {
      ..._mainReportFields(paper),
      'favourable_number': paper.favourableNumbers.join(', '),
      'non_favourable_numbers': paper.nonFavourableNumbers.join(', '),
      'favourable_dates': paper.favourableDates.join(', '),
      'non_favourable_dates': paper.nonFavourableDates.join(', '),
      'color': paper.favourableColors.join(', '),
      'non_favourable_color': paper.nonFavourableColors.join(', '),
      'favourable_alphabets': paper.favourableAlphabets.join(', '),
      'non_favourable_alphabets': paper.nonFavourableAlphabets.join(', '),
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

  /// Fields shared by Main Report's create and update payloads — confirmed
  /// identical in shape for both from a real create request: dates as
  /// `dd-MM-yyyy`, `report_layout`/`report_layout_border` as `cover_N`/
  /// `border_N`, `mobile_no`/`challenges`/`business_name` as real JSON
  /// arrays (carried straight from whichever Case Paper is linked — the
  /// Main Report form has no UI for them), `name_syn_opt`/`b_name_syn_opt`
  /// as JSON arrays of objects, and `remedies` as a `{physical, vastu,
  /// vedic}` object. The Favourable/Non-Favourable fields are deliberately
  /// NOT here — create sends them as joined strings, update as real arrays,
  /// same as every other report type.
  Map<String, dynamic> _mainReportFields(MainReport paper) {
    return {
      'record_type': 'main_report',
      'report_date': formatApiDate(paper.caseDate),
      'first_name': paper.clientFirstName ?? '',
      'middle_name': paper.clientMiddleName ?? '',
      'last_name': paper.clientSurname ?? '',
      'gender': paper.gender?.label ?? '',
      'birth_date':
          paper.dateOfBirth != null ? formatApiDate(paper.dateOfBirth!) : '',
      'nick_name': paper.nickname1 ?? '',
      'opt_nick_name': paper.nickname2 ?? '',
      'mobile_no': paper.mobileNumbers,
      'challenges': paper.challenges,
      'business_name': paper.businessNames,
      'report_language': paper.languageType?.apiValue ?? '',
      'name_syn_opt': paper.nameSynOptions
          .where((o) => !o.isBlank)
          .map((o) => {
                'firstName': o.firstName,
                'middleName': o.middleName,
                'lastName': o.surname,
              })
          .toList(),
      'b_name_syn_opt':
          paper.businessNameSyncs.map((n) => {'name': n}).toList(),
      'remedies': {
        'physical': paper.physicalRemedy.join(', '),
        'vastu': paper.vastuRemedy.join(', '),
        'vedic': paper.vedicRemedy.join(', '),
      },
      'suggested_e_mail': paper.emailSuggestions ?? '',
      'suggested_combinations_for_mobile_number':
          paper.mobileNumberSuggestions ?? '',
      'suggested_total_for_mobile_number':
          paper.suggestedTotalForMobile ?? '',
      'suggested_house_number': paper.suggestedHouseNumbers ?? '',
      'suggested_account_number': paper.suggestedAccountNumber ?? '',
      'other_suggested_remedies': paper.otherRemedies ?? '',
      'report_layout': formatApiCoverLayout(paper.frontCoverLayout),
      'report_layout_border': formatApiBorderLayout(paper.borderLayout),
    };
  }

  /// Shared by the `/reports/case-paper`, `/reports/mini-paper`,
  /// `/reports/mobile-paper` and `/reports/main-paper` endpoints — they all
  /// return `{success, message, data: {case_id}}`. Main Report's payload has
  /// a few non-string fields (arrays, the `remedies`/`name_syn_opt` objects),
  /// unlike the other three's flat string fields. Returns the new `case_id`
  /// as a string, or throws with a user-facing message.
  Future<String> _submitPaper(
    String path,
    Map<String, dynamic> fields, {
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

  @override
  Future<Uint8List> fetchReportPdf(GeneratedReport report) async {
    final path =
        ApiConfig.reportStreamPath(report.kind.apiRecordType, report.id);
    try {
      final response = await dio.get<List<int>>(
        path,
        queryParameters: const {'action': 'view', 'output': 'stream'},
        options: Options(responseType: ResponseType.bytes),
      );
      final data = response.data;
      if (data == null || data.isEmpty) {
        throw Exception('This report has no content yet.');
      }
      return Uint8List.fromList(data);
    } on DioException catch (e) {
      log('$path error response body: ${e.response?.data}');
      throw Exception(_messageFor(e, action: 'load the report'));
    }
  }

  @override
  Future<CasePaper> fetchCasePaperForEdit(String id) async {
    final data = await _fetchPaper(
      '${ApiConfig.createCasePaper}/$id',
      action: 'load the case paper',
    );
    return CasePaper.fromApiJson(data);
  }

  /// Unlike every other edit-fetch endpoint, `/summary`'s `data` nests the
  /// actual record under `casePaperData` (alongside a pre-rendered HTML
  /// preview under `casePaperStr`, which this doesn't need).
  @override
  Future<CasePaper> fetchCasePaperSummary(String id) async {
    final data = await _fetchPaper(
      ApiConfig.caseSummaryPath(id),
      action: 'load the case paper',
    );
    final caseData = data['casePaperData'];
    if (caseData is! Map<String, dynamic>) {
      throw Exception('Could not load the case paper: empty response.');
    }
    return CasePaper.fromApiJson(caseData);
  }

  @override
  Future<MiniReport> fetchMiniReportForEdit(String id) async {
    final data = await _fetchPaper(
      '${ApiConfig.createMiniReport}/$id',
      action: 'load the mini report',
    );
    return MiniReport.fromApiJson(data);
  }

  @override
  Future<MobileReport> fetchMobileReportForEdit(String id) async {
    final data = await _fetchPaper(
      '${ApiConfig.createMobileReport}/$id',
      action: 'load the mobile report',
    );
    return MobileReport.fromApiJson(data);
  }

  @override
  Future<MainReport> fetchMainReportForEdit(String id) async {
    final data = await _fetchPaper(
      '${ApiConfig.createMainReport}/$id',
      action: 'load the main report',
    );
    return MainReport.fromApiJson(data);
  }

  @override
  Future<GeneratedReport> updateCasePaper(String id, CasePaper paper) async {
    final fields = {
      'record_type': 'casepaper',
      'report_date': formatApiDate(DateTime.now()),
      'first_name': paper.name,
      'last_name': paper.surname,
      'birth_date': formatApiDate(paper.dateOfBirth),
      'middle_name': paper.middleName ?? '',
      'nick_name': paper.nickname1 ?? '',
      'opt_nick_name': paper.nickname2 ?? '',
      'gender': paper.gender?.label ?? '',
      'report_language': paper.languageType?.apiValue ?? '',
      'mobile_no': paper.mobileNumbers,
      'challenges': paper.challenges,
      'business_name': paper.businessNames,
      'favourable_number': paper.favourableNumbers,
      'non_favourable_numbers': paper.nonFavourableNumbers,
    };
    await _updatePaper(
      '${ApiConfig.createCasePaper}/$id',
      fields,
      action: 'update the case paper',
    );
    return GeneratedReport(
      id: id,
      kind: ReportKind.casePaper,
      clientName: paper.fullName,
      createdOn: DateTime.now(),
      status: ReportStatus.ready,
      pages: 6 + paper.challenges.length + paper.businessNames.length,
    );
  }

  @override
  Future<GeneratedReport> updateMiniReport(String id, MiniReport paper) async {
    final fields = {
      'record_type': 'mini_report',
      'report_date': formatApiDate(DateTime.now()),
      'first_name': paper.name,
      'last_name': paper.surname,
      'birth_date': formatApiDate(paper.dateOfBirth),
      'middle_name': paper.middleName ?? '',
      'nick_name': paper.nickname1 ?? '',
      'opt_nick_name': paper.nickname2 ?? '',
      'gender': paper.gender?.label ?? '',
      'report_language': paper.languageType?.apiValue ?? '',
      'mobile_no': paper.mobileNumbers,
      'challenges': paper.challenges,
      'business_name': paper.businessNames,
      'report_layout': formatApiCoverLayout(paper.frontCoverLayout),
      'report_layout_border': formatApiBorderLayout(paper.borderLayout),
    };
    await _updatePaper(
      '${ApiConfig.createMiniReport}/$id',
      fields,
      action: 'update the mini report',
    );
    return GeneratedReport(
      id: id,
      kind: ReportKind.mini,
      clientName: paper.fullName,
      createdOn: DateTime.now(),
      status: ReportStatus.ready,
      pages: 8 + paper.challenges.length + paper.businessNames.length,
    );
  }

  @override
  Future<GeneratedReport> updateMobileReport(
    String id,
    MobileReport paper,
  ) async {
    final fields = {
      'record_type': 'mobile_report',
      'report_date': formatApiDate(DateTime.now()),
      'first_name': paper.name,
      'last_name': paper.surname,
      'middle_name': paper.middleName ?? '',
      'report_language': paper.languageType?.apiValue ?? '',
      'mobile_no': paper.mobileNumbers,
      'report_layout': formatApiCoverLayout(paper.frontCoverLayout),
      'report_layout_border': formatApiBorderLayout(paper.borderLayout),
    };
    await _updatePaper(
      '${ApiConfig.createMobileReport}/$id',
      fields,
      action: 'update the mobile report',
    );
    return GeneratedReport(
      id: id,
      kind: ReportKind.mobile,
      clientName: paper.fullName,
      createdOn: DateTime.now(),
      status: ReportStatus.ready,
      pages: 4 + paper.mobileNumbers.length,
    );
  }

  @override
  Future<GeneratedReport> updateMainReport(String id, MainReport paper) async {
    final fields = {
      ..._mainReportFields(paper),
      'favourable_number': paper.favourableNumbers,
      'non_favourable_numbers': paper.nonFavourableNumbers,
      'favourable_dates': paper.favourableDates,
      'non_favourable_dates': paper.nonFavourableDates,
      'color': paper.favourableColors,
      'non_favourable_color': paper.nonFavourableColors,
      'favourable_alphabets': paper.favourableAlphabets,
      'non_favourable_alphabets': paper.nonFavourableAlphabets,
    };
    await _updatePaper(
      '${ApiConfig.createMainReport}/$id',
      fields,
      action: 'update the main report',
    );
    return GeneratedReport(
      id: id,
      kind: ReportKind.main,
      clientName: paper.clientName,
      createdOn: DateTime.now(),
      status: ReportStatus.ready,
      pages: 20 +
          paper.nameSynOptions.length * 2 +
          paper.businessNameSyncs.length,
    );
  }

  @override
  Future<List<CasePaperSearchResult>> searchCasePapers(String text) async {
    try {
      final response = await dio.post<Map<String, dynamic>>(
        ApiConfig.searchCasePaper,
        data: {'text': text},
      );
      final body = response.data ?? const {};
      if (body['success'] != true) return const [];
      final rows = (body['data'] as List?) ?? const [];
      return rows
          .cast<Map<String, dynamic>>()
          .map(CasePaperSearchResult.fromApiJson)
          .toList();
    } on DioException catch (e) {
      log('${ApiConfig.searchCasePaper} error response body: ${e.response?.data}');
      throw Exception(_messageFor(e, action: 'search case papers'));
    }
  }

  /// GETs an existing report's full data for the Edit form. Returns the
  /// `data` object from `{success, data: {...}}`.
  Future<Map<String, dynamic>> _fetchPaper(
    String path, {
    required String action,
  }) async {
    log('$path GET request');
    try {
      final response = await dio.get<Map<String, dynamic>>(path);
      final body = response.data ?? const {};
      log('$path response body: $body');
      if (body['success'] != true) {
        throw Exception(body['message'] as String? ?? 'Could not $action.');
      }
      final data = body['data'];
      if (data is! Map<String, dynamic>) {
        throw Exception('Could not $action: empty response.');
      }
      return data;
    } on DioException catch (e) {
      log('$path error response body: ${e.response?.data}');
      throw Exception(_messageFor(e, action: action));
    }
  }

  /// PUTs changes to an existing report. Shares the create endpoints' path
  /// (`/reports/case-paper/{id}`, etc.) and `{success, message}` response
  /// shape, but — unlike create — sends list fields (`mobile_no`,
  /// `challenges`, `business_name`) as real JSON arrays and dates as
  /// `dd-MM-yyyy`, matching what the edit-fetch GET returns.
  Future<void> _updatePaper(
    String path,
    Map<String, dynamic> fields, {
    required String action,
  }) async {
    log('$path PUT request fields: $fields');
    try {
      final response = await dio.put<Map<String, dynamic>>(path, data: fields);
      final body = response.data ?? const {};
      log('$path PUT response body: $body');
      if (body['success'] != true) {
        throw Exception(body['message'] as String? ?? 'Could not $action.');
      }
    } on DioException catch (e) {
      log('$path PUT error response body: ${e.response?.data}');
      throw Exception(_messageFor(e, action: action));
    }
  }

  /// Deletes the shared case-paper record behind [id]. Confirmed real
  /// request/response shape: `POST {ids: [<int>]}` →
  /// `{success, message, affectedRows}`.
  @override
  Future<void> deleteReport(String id) async {
    final numericId = int.tryParse(id);
    if (numericId == null) {
      throw Exception('This report can\'t be deleted.');
    }
    log('${ApiConfig.deleteCasePaper} request ids: [$numericId]');
    try {
      final response = await dio.post<Map<String, dynamic>>(
        ApiConfig.deleteCasePaper,
        data: {'ids': [numericId]},
      );
      final body = response.data ?? const {};
      log('${ApiConfig.deleteCasePaper} response body: $body');
      if (body['success'] != true) {
        throw Exception(
            body['message'] as String? ?? 'Could not delete the report.');
      }
    } on DioException catch (e) {
      log('${ApiConfig.deleteCasePaper} error response body: ${e.response?.data}');
      throw Exception(_messageFor(e, action: 'delete the report'));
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
