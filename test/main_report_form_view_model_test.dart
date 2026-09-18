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

  @override
  Future<PagedResult<GeneratedReport>> getReports({
    int page = 1,
    int limit = 20,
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
}

void main() {
  test('requires a first name and surname in Name Syn Option 1', () async {
    final repo = _CapturingRepository();
    final vm = MainReportFormViewModel(repository: repo);

    expect(await vm.save(), isFalse);
    vm.setNameSyn(0, firstName: 'Asha');
    expect(await vm.save(), isFalse);

    vm.setNameSyn(0, surname: 'Rao');
    vm.setPhysicalRemedy('Gemstone');
    vm.setFavourableColors('Green');
    vm.setFavourableAlphabets('A');

    expect(await vm.save(), isTrue);
    expect(repo.created!.clientName, 'Asha Rao');
    expect(repo.created!.physicalRemedy, 'Gemstone');
    expect(repo.created!.favourableColors, 'Green');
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

  test('blank name syn options are dropped from the composed report', () async {
    final repo = _CapturingRepository();
    final vm = MainReportFormViewModel(repository: repo);
    vm.setNameSyn(0, firstName: 'Asha', surname: 'Rao');
    vm.addNameSyn(); // stays blank

    await vm.save();
    expect(repo.created!.nameSynOptions.length, 1);
  });
}
