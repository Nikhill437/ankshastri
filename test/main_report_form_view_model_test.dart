import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import 'package:ankshastri/data/models/case_paper.dart';
import 'package:ankshastri/data/models/generated_report.dart';
import 'package:ankshastri/data/models/main_report.dart';
import 'package:ankshastri/data/models/mini_report.dart';
import 'package:ankshastri/data/models/mobile_report.dart';
import 'package:ankshastri/data/models/paged_result.dart';
import 'package:ankshastri/data/repositories/report_repository.dart';
import 'package:ankshastri/viewmodels/main_report_form_view_model.dart';

class _CapturingRepository implements ReportRepository {
  MainReport? created;
  MainReport? updated;
  String? updatedId;
  MainReport? editFixture;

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
  Future<GeneratedReport> createMobileReport(MobileReport report) async =>
      throw UnimplementedError();

  @override
  Future<GeneratedReport> createMiniReport(MiniReport report) async =>
      throw UnimplementedError();

  @override
  Future<GeneratedReport> createMainReport(MainReport report) async {
    created = report;
    return GeneratedReport(
      id: 'mx1',
      kind: ReportKind.main,
      clientName: report.clientName,
      createdOn: DateTime(2025, 6, 1),
      status: ReportStatus.ready,
      pages: 24,
    );
  }

  @override
  Future<Uint8List> fetchReportPdf(GeneratedReport report) async =>
      throw UnimplementedError();

  CasePaper linkedCasePaperFixture = CasePaper(
    name: 'Asha',
    surname: 'Rao',
    dateOfBirth: DateTime(1994, 3, 21),
  );

  @override
  Future<CasePaper> fetchCasePaperForEdit(String id) async =>
      linkedCasePaperFixture;

  @override
  Future<CasePaper> fetchCasePaperSummary(String id) async =>
      linkedCasePaperFixture;

  @override
  Future<MobileReport> fetchMobileReportForEdit(String id) async =>
      throw UnimplementedError();

  @override
  Future<MiniReport> fetchMiniReportForEdit(String id) async =>
      throw UnimplementedError();

  @override
  Future<MainReport> fetchMainReportForEdit(String id) async => editFixture!;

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
  Future<GeneratedReport> updateMainReport(String id, MainReport paper) async {
    updatedId = id;
    updated = paper;
    return GeneratedReport(
      id: id,
      kind: ReportKind.main,
      clientName: paper.clientName,
      createdOn: DateTime(2025, 6, 1),
      status: ReportStatus.ready,
      pages: 24,
    );
  }

  @override
  Future<List<CasePaperSearchResult>> searchCasePapers(String text) async =>
      throw UnimplementedError();

  @override
  Future<void> deleteReport(String id) async => throw UnimplementedError();
}

void main() {
  test('requires a linked Case Paper and a language', () async {
    final repo = _CapturingRepository();
    final vm = MainReportFormViewModel(repository: repo);

    expect(await vm.save(), isFalse); // nothing linked yet
    await vm.setLinkedCasePaper(const CasePaperSearchResult(
      caseId: 'cp1',
      firstName: 'Asha',
      lastName: 'Rao',
    ));
    expect(await vm.save(), isFalse); // no language

    vm.setLanguageType(Language.hindi);
    vm.setPhysicalRemedy(['Gemstone']);
    vm.setFavourableColors(['Green']);
    vm.setFavourableAlphabets(['A']);

    expect(await vm.save(), isTrue);
    expect(repo.created!.clientName, 'Asha Rao');
    expect(repo.created!.clientFirstName, 'Asha');
    expect(repo.created!.clientSurname, 'Rao');
    expect(repo.created!.physicalRemedy, ['Gemstone']);
    expect(repo.created!.favourableColors, ['Green']);
    expect(vm.created!.id, 'mx1');
  });

  test('name syn options and business rows add / remove, keeping one', () {
    final vm = MainReportFormViewModel(repository: _CapturingRepository());
    vm.addNameSyn();
    expect(vm.nameSynOptions.length, 2);
    vm.removeNameSyn(0);
    vm.removeNameSyn(0);
    expect(vm.nameSynOptions.length, 1);

    vm.addBusinessNameSync();
    expect(vm.businessNameSyncs.length, 2);
  });

  test('business name syncs cap at 5, and removing one allows adding again',
      () {
    final vm = MainReportFormViewModel(repository: _CapturingRepository());
    for (var i = 0; i < 10; i++) {
      vm.addBusinessNameSync();
    }
    expect(vm.businessNameSyncs.length, 5);

    vm.removeBusinessNameSync(0);
    expect(vm.businessNameSyncs.length, 4);
    vm.addBusinessNameSync();
    expect(vm.businessNameSyncs.length, 5);
    vm.addBusinessNameSync();
    expect(vm.businessNameSyncs.length, 5);
  });

  test('blank name syn options are dropped from the composed report', () async {
    final repo = _CapturingRepository();
    final vm = MainReportFormViewModel(repository: repo);
    await vm.setLinkedCasePaper(
      const CasePaperSearchResult(caseId: 'cp1', firstName: 'Asha', lastName: 'Rao'),
    );
    vm.setNameSyn(0, firstName: 'Priya', surname: 'Deshpande');
    vm.addNameSyn(); // stays blank
    vm.setLanguageType(Language.hindi);

    await vm.save();
    expect(repo.created!.nameSynOptions.length, 1);
  });

  test('composes the selected language type for the repository', () async {
    final repo = _CapturingRepository();
    final vm = MainReportFormViewModel(repository: repo);
    await vm.setLinkedCasePaper(
      const CasePaperSearchResult(caseId: 'cp1', firstName: 'Asha', lastName: 'Rao'),
    );
    vm.setLanguageType(Language.hindi);

    expect(await vm.save(), isTrue);
    expect(repo.created!.languageType, Language.hindi);
  });
}
