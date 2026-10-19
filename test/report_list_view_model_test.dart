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
  final List<String> deletedIds = [];
  final List<String?> requestedCaseIds = [];

  @override
  Future<PagedResult<GeneratedReport>> getReports({
    int page = 1,
    int limit = 20,
    String? caseId,
  }) async {
    requestedCaseIds.add(caseId);
    // A real API response is a fresh list each call, independent of
    // whatever the VM does with it afterwards — copy here so the fake
    // matches that instead of aliasing [reports] directly.
    final items = caseId == null || caseId.isEmpty
        ? List<GeneratedReport>.of(reports)
        : reports.where((r) => r.id == caseId).toList();
    return PagedResult(
      items: items,
      page: 1,
      totalPages: 1,
      totalRecords: items.length,
    );
  }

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
  Future<CasePaper> fetchCasePaperSummary(String id) async =>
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

  @override
  Future<void> deleteReport(String id) async {
    if (fail) throw Exception('could not delete');
    deletedIds.add(id);
    reports.removeWhere((r) => r.id == id);
  }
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

  test('deleteReport removes the report and lowers the total count',
      () async {
    final repo = _FakeReportRepository([
      _report('1', ReportKind.casePaper),
      _report('2', ReportKind.main),
    ]);
    final vm = ReportListViewModel(repository: repo);
    await vm.load();

    final target = vm.reports.first;
    await vm.deleteReport(target);

    expect(repo.deletedIds, [target.id]);
    expect(vm.totalCount, 1);
    expect(vm.reports, hasLength(1));
    expect(vm.reports.any((r) => r.id == target.id), isFalse);
  });

  test('deleteReport removes every entry sharing the deleted id', () async {
    final repo = _FakeReportRepository([
      _report('1', ReportKind.casePaper),
      _report('1', ReportKind.main),
      _report('2', ReportKind.mini),
    ]);
    final vm = ReportListViewModel(repository: repo);
    await vm.load();

    await vm.deleteReport(_report('1', ReportKind.casePaper));

    expect(vm.totalCount, 1);
    expect(vm.reports.map((r) => r.id), ['2']);
  });

  test('deleteReport failure throws and leaves the list untouched',
      () async {
    final repo = _FakeReportRepository([_report('1', ReportKind.casePaper)])
      ..fail = true;
    final vm = ReportListViewModel(repository: repo);
    await vm.load();

    await expectLater(vm.deleteReport(vm.reports.first), throwsException);
    expect(vm.totalCount, 1);
  });

  test('search sends a case_id filter and replaces the list', () async {
    final repo = _FakeReportRepository([
      _report('1', ReportKind.casePaper),
      _report('2', ReportKind.main),
    ]);
    final vm = ReportListViewModel(repository: repo);
    await vm.load();
    expect(vm.totalCount, 2);

    await vm.search('2');

    expect(vm.searchQuery, '2');
    expect(repo.requestedCaseIds.last, '2');
    expect(vm.reports.map((r) => r.id), ['2']);
    expect(vm.totalCount, 1);
  });

  test('clearing the search reloads the full list', () async {
    final repo = _FakeReportRepository([
      _report('1', ReportKind.casePaper),
      _report('2', ReportKind.main),
    ]);
    final vm = ReportListViewModel(repository: repo);
    await vm.load();
    await vm.search('2');
    expect(vm.totalCount, 1);

    await vm.search('');

    expect(repo.requestedCaseIds.last, isNull);
    expect(vm.totalCount, 2);
  });
}
