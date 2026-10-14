import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import 'package:ankshastri/data/models/case_paper.dart';
import 'package:ankshastri/data/models/generated_report.dart';
import 'package:ankshastri/data/models/main_report.dart';
import 'package:ankshastri/data/models/mini_report.dart';
import 'package:ankshastri/data/models/mobile_report.dart';
import 'package:ankshastri/data/models/paged_result.dart';
import 'package:ankshastri/data/repositories/report_repository.dart';
import 'package:ankshastri/viewmodels/report_list_view_model.dart';

GeneratedReport _report(String id, ReportKind kind) => GeneratedReport(
      id: id,
      kind: kind,
      clientName: 'Client $id',
      createdOn: DateTime(2025, 1, int.parse(id)),
      status: ReportStatus.ready,
      pages: 6,
    );

class _FakeReportRepository implements ReportRepository {
  _FakeReportRepository(this.reports);
  final List<GeneratedReport> reports;
  bool fail = false;

  @override
  Future<PagedResult<GeneratedReport>> getReports({
    int page = 1,
    int limit = 20,
  }) async =>
      PagedResult(
        items: reports,
        page: 1,
        totalPages: 1,
        totalRecords: reports.length,
      );

  @override
  Future<GeneratedReport> generate({
    required ReportKind kind,
    required String clientName,
  }) async {
    if (fail) throw Exception('quota exceeded');
    return _report('9', kind);
  }

  @override
  Future<GeneratedReport> createCasePaper(CasePaper paper) async {
    if (fail) throw Exception('quota exceeded');
    return _report('9', ReportKind.casePaper);
  }

  @override
  Future<GeneratedReport> createMobileReport(MobileReport report) async {
    if (fail) throw Exception('quota exceeded');
    return _report('9', ReportKind.mobile);
  }

  @override
  Future<GeneratedReport> createMiniReport(MiniReport report) async {
    if (fail) throw Exception('quota exceeded');
    return _report('9', ReportKind.mini);
  }

  @override
  Future<GeneratedReport> createMainReport(MainReport report) async {
    if (fail) throw Exception('quota exceeded');
    return _report('9', ReportKind.main);
  }

  @override
  Future<Uint8List> fetchReportPdf(GeneratedReport report) async =>
      throw UnimplementedError();

  @override
  Future<CasePaper> fetchCasePaperForEdit(String id) async =>
      throw UnimplementedError();

  @override
  Future<MobileReport> fetchMobileReportForEdit(String id) async =>
      throw UnimplementedError();

  @override
  Future<MiniReport> fetchMiniReportForEdit(String id) async =>
      throw UnimplementedError();

  @override
  Future<MainReport> fetchMainReportForEdit(String id) async =>
      throw UnimplementedError();

  @override
  Future<GeneratedReport> updateCasePaper(String id, CasePaper paper) async =>
      throw UnimplementedError();

  @override
  Future<GeneratedReport> updateMobileReport(
          String id, MobileReport report) async =>
      throw UnimplementedError();

  @override
  Future<GeneratedReport> updateMiniReport(
          String id, MiniReport report) async =>
      throw UnimplementedError();

  @override
  Future<GeneratedReport> updateMainReport(
          String id, MainReport report) async =>
      throw UnimplementedError();

  @override
  Future<List<CasePaperSearchResult>> searchCasePapers(String text) async =>
      throw UnimplementedError();
}

void main() {
  test('loads and filters by report type', () async {
    final vm = ReportListViewModel(
      repository: _FakeReportRepository([
        _report('1', ReportKind.casePaper),
        _report('2', ReportKind.main),
      ]),
    );
    await vm.load();

    expect(vm.totalCount, 2);
    vm.setKindFilter(ReportKind.main);
    expect(vm.reports.single.kind, ReportKind.main);
  });

  test('generate prepends a report without leaving success state', () async {
    final vm = ReportListViewModel(
      repository: _FakeReportRepository([_report('1', ReportKind.mini)]),
    );
    await vm.load();

    final created =
        await vm.generate(kind: ReportKind.main, clientName: 'Asha');

    expect(created, isNotNull);
    expect(vm.isSuccess, isTrue);
    expect(vm.reports.first.kind, ReportKind.main);
    expect(vm.totalCount, 2);
  });

  test('applyNewReport prepends an externally created report', () async {
    final vm = ReportListViewModel(
      repository: _FakeReportRepository([_report('1', ReportKind.mini)]),
    );
    await vm.load();

    vm.applyNewReport(_report('2', ReportKind.casePaper));
    expect(vm.totalCount, 2);
    expect(vm.reports.first.kind, ReportKind.casePaper);
  });

  test('generate failure sets generateError and keeps the list', () async {
    final repo = _FakeReportRepository([_report('1', ReportKind.mini)])
      ..fail = true;
    final vm = ReportListViewModel(repository: repo);
    await vm.load();

    final created =
        await vm.generate(kind: ReportKind.main, clientName: 'Asha');

    expect(created, isNull);
    expect(vm.generateError, isNotNull);
    expect(vm.isSuccess, isTrue);
    expect(vm.totalCount, 1);
  });
}
