import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import 'package:ankshastri/data/models/case_paper.dart';
import 'package:ankshastri/data/models/generated_report.dart';
import 'package:ankshastri/data/models/main_report.dart';
import 'package:ankshastri/data/models/mini_report.dart';
import 'package:ankshastri/data/models/mobile_report.dart';
import 'package:ankshastri/data/models/paged_result.dart';
import 'package:ankshastri/data/repositories/report_repository.dart';
import 'package:ankshastri/viewmodels/mobile_report_form_view_model.dart';

class _CapturingRepository implements ReportRepository {
  MobileReport? created;
  MobileReport? updated;
  String? updatedId;
  MobileReport? editFixture;

  @override
  Future<PagedResult<GeneratedReport>> getReports({
    int page = 1,
    int limit = 20,
    String? caseId,
  }) async =>
      const PagedResult(items: [], page: 1, totalPages: 1, totalRecords: 0);

  @override
  Future<GeneratedReport> generate({
    required ReportKind kind,
    required String clientName,
  }) async =>
      throw UnimplementedError();

  @override
  Future<GeneratedReport> createCasePaper(CasePaper paper) async =>
      throw UnimplementedError();

  @override
  Future<GeneratedReport> createMiniReport(MiniReport report) async =>
      throw UnimplementedError();

  @override
  Future<GeneratedReport> createMobileReport(MobileReport report) async {
    created = report;
    return GeneratedReport(
      id: 'mr1',
      kind: ReportKind.mobile,
      clientName: report.fullName,
      createdOn: DateTime(2025, 6, 1),
      status: ReportStatus.ready,
      pages: 6,
    );
  }

  @override
  Future<GeneratedReport> createMainReport(MainReport report) async =>
      throw UnimplementedError();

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
      editFixture!;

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
      String id, MobileReport paper) async {
    updatedId = id;
    updated = paper;
    return GeneratedReport(
      id: id,
      kind: ReportKind.mobile,
      clientName: paper.fullName,
      createdOn: DateTime(2025, 6, 1),
      status: ReportStatus.ready,
      pages: 6,
    );
  }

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
  Future<void> deleteReport(String id) async => throw UnimplementedError();
}

void main() {
  test('requires name, surname and language', () async {
    final repo = _CapturingRepository();
    final vm = MobileReportFormViewModel(repository: repo);

    expect(await vm.save(), isFalse);
    vm.setName('Asha');
    vm.setSurname('Rao');
    expect(await vm.save(), isFalse); // no language

    vm.setLanguageType(Language.hindi);
    expect(await vm.save(), isTrue);
    expect(repo.created!.fullName, 'Asha Rao');
    expect(repo.created!.mobileNumbers, isEmpty);
    expect(vm.created!.id, 'mr1');
  });

  test('template selections are carried into the composed report', () async {
    final repo = _CapturingRepository();
    final vm = MobileReportFormViewModel(repository: repo);
    vm.setName('A');
    vm.setSurname('B');
    vm.setLanguageType(Language.hindi);
    vm.setMobileNumber(0, '9876543210');
    vm.setFrontCoverLayout(2);
    vm.setBorderLayout(3);

    await vm.save();
    expect(repo.created!.frontCoverLayout, 2);
    expect(repo.created!.borderLayout, 3);
  });

  test('rejects a name or surname with non-alphabet characters', () async {
    final vm = MobileReportFormViewModel(repository: _CapturingRepository());
    vm.setName('Asha2');
    vm.setSurname('Rao');
    vm.setMobileNumber(0, '9800000000');

    expect(await vm.save(), isFalse);
    expect(vm.errorMessage, contains('alphabets'));
  });

  test('rejects a mobile number that is not exactly 10 digits', () async {
    final repo = _CapturingRepository();
    final vm = MobileReportFormViewModel(repository: repo);
    vm.setName('Asha');
    vm.setSurname('Rao');
    vm.setLanguageType(Language.hindi);
    vm.setMobileNumber(0, '12345');

    expect(await vm.save(), isFalse);
    expect(vm.errorMessage, contains('10 digit'));

    vm.setMobileNumber(0, '9876543210');
    expect(await vm.save(), isTrue);
    expect(repo.created!.mobileNumbers, ['9876543210']);
  });

  test('composes the selected language type for the repository', () async {
    final repo = _CapturingRepository();
    final vm = MobileReportFormViewModel(repository: repo);
    vm.setName('Asha');
    vm.setSurname('Rao');
    vm.setMobileNumber(0, '9876543210');
    vm.setLanguageType(Language.marathi);

    expect(await vm.save(), isTrue);
    expect(repo.created!.languageType, Language.marathi);
  });

  test('mobile number rows add and remove, keeping at least one', () {
    final vm = MobileReportFormViewModel(repository: _CapturingRepository());
    vm.addMobileNumber();
    expect(vm.mobileNumbers.length, 2);
    vm.removeMobileNumber(0);
    vm.removeMobileNumber(0);
    expect(vm.mobileNumbers.length, 1);
  });

  test('mobile numbers cap at 5, and removing one allows adding again', () {
    final vm = MobileReportFormViewModel(repository: _CapturingRepository());
    for (var i = 0; i < 10; i++) {
      vm.addMobileNumber();
    }
    expect(vm.mobileNumbers.length, 5);

    vm.removeMobileNumber(0);
    expect(vm.mobileNumbers.length, 4);
    vm.addMobileNumber();
    expect(vm.mobileNumbers.length, 5);
    vm.addMobileNumber();
    expect(vm.mobileNumbers.length, 5);
  });
}
