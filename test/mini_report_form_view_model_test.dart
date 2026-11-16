import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import 'package:ankshastri/data/models/case_paper.dart';
import 'package:ankshastri/data/models/generated_report.dart';
import 'package:ankshastri/data/models/main_report.dart';
import 'package:ankshastri/data/models/mini_report.dart';
import 'package:ankshastri/data/models/mobile_report.dart';
import 'package:ankshastri/data/models/paged_result.dart';
import 'package:ankshastri/data/repositories/report_repository.dart';
import 'package:ankshastri/viewmodels/mini_report_form_view_model.dart';

class _CapturingRepository implements ReportRepository {
  MiniReport? created;
  MiniReport? updated;
  String? updatedId;
  MiniReport? editFixture;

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
  Future<GeneratedReport> createMiniReport(MiniReport report) async {
    created = report;
    return GeneratedReport(
      id: 'mn1',
      kind: ReportKind.mini,
      clientName: report.fullName,
      createdOn: DateTime(2025, 6, 1),
      status: ReportStatus.ready,
      pages: 12,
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
      throw UnimplementedError();

  @override
  Future<MiniReport> fetchMiniReportForEdit(String id) async => editFixture!;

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
  Future<GeneratedReport> updateMiniReport(String id, MiniReport paper) async {
    updatedId = id;
    updated = paper;
    return GeneratedReport(
      id: id,
      kind: ReportKind.mini,
      clientName: paper.fullName,
      createdOn: DateTime(2025, 6, 1),
      status: ReportStatus.ready,
      pages: 12,
    );
  }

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
  test(
      'requires name, surname, dob, gender, language and one challenge',
      () async {
    final repo = _CapturingRepository();
    final vm = MiniReportFormViewModel(repository: repo);

    expect(await vm.save(), isFalse);
    vm.setName('Asha');
    vm.setSurname('Rao');
    expect(await vm.save(), isFalse);
    vm.setDateOfBirth(DateTime(1994, 3, 21));
    expect(await vm.save(), isFalse); // no gender
    vm.setGender(Gender.male);
    expect(await vm.save(), isFalse); // no language
    vm.setLanguageType(Language.hindi);
    expect(await vm.save(), isFalse); // no challenge

    vm.setChallenge(0, 'Health');
    vm.setBusinessName(0, 'Rao & Co');
    vm.setFrontCoverLayout(1);
    vm.setBorderLayout(4);

    expect(await vm.save(), isTrue);
    expect(repo.created!.fullName, 'Asha Rao');
    expect(repo.created!.challenges, ['Health']);
    expect(repo.created!.businessNames, ['Rao & Co']);
    expect(repo.created!.mobileNumbers, isEmpty);
    expect(repo.created!.frontCoverLayout, 1);
    expect(repo.created!.borderLayout, 4);
    expect(vm.created!.id, 'mn1');
  });

  test('numerology is null until dob is set', () {
    final vm = MiniReportFormViewModel(repository: _CapturingRepository());
    expect(vm.numerology, isNull);
    vm.setDateOfBirth(DateTime(1990, 1, 29));
    expect(vm.numerology!.$1, 2);
  });

  test('rejects a name or surname with non-alphabet characters', () async {
    final vm = MiniReportFormViewModel(repository: _CapturingRepository());
    vm.setName('Asha2');
    vm.setSurname('Rao');
    vm.setDateOfBirth(DateTime(1994, 3, 21));
    vm.setChallenge(0, 'Health');

    expect(await vm.save(), isFalse);
    expect(vm.errorMessage, contains('alphabets'));
  });

  test('rejects a mobile number that is not exactly 10 digits', () async {
    final repo = _CapturingRepository();
    final vm = MiniReportFormViewModel(repository: repo);
    vm.setName('Asha');
    vm.setSurname('Rao');
    vm.setDateOfBirth(DateTime(1994, 3, 21));
    vm.setGender(Gender.male);
    vm.setChallenge(0, 'Health');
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
    final vm = MiniReportFormViewModel(repository: repo);
    vm.setName('Asha');
    vm.setSurname('Rao');
    vm.setDateOfBirth(DateTime(1994, 3, 21));
    vm.setGender(Gender.male);
    vm.setChallenge(0, 'Health');
    vm.setLanguageType(Language.hindi);
    vm.setMobileNumber(0, '9876543210');

    expect(await vm.save(), isTrue);
    expect(repo.created!.languageType, Language.hindi);
  });

  test(
      'challenges, business names and mobile numbers each cap at 5, and '
      'removing one allows adding again', () {
    final vm = MiniReportFormViewModel(repository: _CapturingRepository());
    for (var i = 0; i < 10; i++) {
      vm.addChallenge();
      vm.addBusinessName();
      vm.addMobileNumber();
    }
    expect(vm.challenges.length, 5);
    expect(vm.businessNames.length, 5);
    expect(vm.mobileNumbers.length, 5);

    vm.removeBusinessName(0);
    expect(vm.businessNames.length, 4);
    vm.addBusinessName();
    expect(vm.businessNames.length, 5);
    vm.addBusinessName();
    expect(vm.businessNames.length, 5);
  });
}
