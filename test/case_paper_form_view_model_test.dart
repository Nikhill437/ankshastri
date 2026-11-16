import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import 'package:ankshastri/data/models/case_paper.dart';
import 'package:ankshastri/data/models/generated_report.dart';
import 'package:ankshastri/data/models/main_report.dart';
import 'package:ankshastri/data/models/mini_report.dart';
import 'package:ankshastri/data/models/mobile_report.dart';
import 'package:ankshastri/data/models/paged_result.dart';
import 'package:ankshastri/data/repositories/report_repository.dart';
import 'package:ankshastri/viewmodels/case_paper_form_view_model.dart';

class _CapturingRepository implements ReportRepository {
  CasePaper? created;
  CasePaper? updated;
  String? updatedId;
  CasePaper? editFixture;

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
  Future<GeneratedReport> createCasePaper(CasePaper paper) async {
    created = paper;
    return GeneratedReport(
      id: 'cp1',
      kind: ReportKind.casePaper,
      clientName: paper.fullName,
      createdOn: DateTime(2025, 6, 1),
      status: ReportStatus.ready,
      pages: 8,
    );
  }

  @override
  Future<GeneratedReport> createMobileReport(MobileReport report) async =>
      throw UnimplementedError();

  @override
  Future<GeneratedReport> createMiniReport(MiniReport report) async =>
      throw UnimplementedError();

  @override
  Future<GeneratedReport> createMainReport(MainReport report) async =>
      throw UnimplementedError();

  @override
  Future<Uint8List> fetchReportPdf(GeneratedReport report) async =>
      throw UnimplementedError();

  @override
  Future<CasePaper> fetchCasePaperForEdit(String id) async => editFixture!;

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
  Future<GeneratedReport> updateCasePaper(String id, CasePaper paper) async {
    updatedId = id;
    updated = paper;
    return GeneratedReport(
      id: id,
      kind: ReportKind.casePaper,
      clientName: paper.fullName,
      createdOn: DateTime(2025, 6, 1),
      status: ReportStatus.ready,
      pages: 8,
    );
  }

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
  Future<void> deleteReport(String id) async => throw UnimplementedError();
}

void main() {
  test(
      'requires name, surname, dob, gender, language and at least one challenge',
      () async {
    final repo = _CapturingRepository();
    final vm = CasePaperFormViewModel(repository: repo);

    expect(await vm.save(), isFalse);
    vm.setName('Asha');
    vm.setSurname('Rao');
    expect(await vm.save(), isFalse); // no dob
    vm.setDateOfBirth(DateTime(1994, 3, 21));
    expect(await vm.save(), isFalse); // no gender
    vm.setGender(Gender.female);
    expect(await vm.save(), isFalse); // no language
    vm.setLanguageType(Language.hindi);
    expect(await vm.save(), isFalse); // no challenge

    vm.setChallenge(0, 'Health');
    expect(await vm.save(), isTrue);
    expect(repo.created!.fullName, 'Asha Rao');
    expect(repo.created!.challenges, ['Health']);
    expect(repo.created!.mobileNumbers, isEmpty);
    expect(vm.created!.id, 'cp1');
  });

  test('numerology is null until a dob is set, then reduced', () {
    final vm = CasePaperFormViewModel(repository: _CapturingRepository());
    expect(vm.numerology, isNull);

    vm.setDateOfBirth(DateTime(1990, 1, 29)); // day 29 -> 2+9=11 -> 2
    expect(vm.numerology!.$1, 2);
  });

  test('rejects a name or surname with non-alphabet characters', () async {
    final vm = CasePaperFormViewModel(repository: _CapturingRepository());
    vm.setName('Asha2');
    vm.setSurname('Rao');
    vm.setDateOfBirth(DateTime(1994, 3, 21));
    vm.setChallenge(0, 'Health');

    expect(await vm.save(), isFalse);
    expect(vm.errorMessage, contains('alphabets'));
  });

  test('rejects a mobile number that is not exactly 10 digits', () async {
    final repo = _CapturingRepository();
    final vm = CasePaperFormViewModel(repository: repo);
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
    final vm = CasePaperFormViewModel(repository: repo);
    vm.setName('Asha');
    vm.setSurname('Rao');
    vm.setDateOfBirth(DateTime(1994, 3, 21));
    vm.setGender(Gender.male);
    vm.setChallenge(0, 'Health');
    vm.setLanguageType(Language.marathi);
    vm.setMobileNumber(0, '9876543210');

    expect(await vm.save(), isTrue);
    expect(repo.created!.languageType, Language.marathi);
  });

  test('loadForEdit prefills from the repository, save() then updates',
      () async {
    final repo = _CapturingRepository()
      ..editFixture = CasePaper(
        name: 'Edit',
        surname: 'Me',
        dateOfBirth: DateTime(1990, 5, 4),
        gender: Gender.female,
        languageType: Language.hindi,
        challenges: const ['Health'],
        mobileNumbers: const ['9876543210'],
      );
    final vm = CasePaperFormViewModel(repository: repo, editId: '2730');

    expect(vm.isEditing, isTrue);
    expect(vm.isLoaded, isFalse);

    await vm.loadForEdit();
    expect(vm.isLoaded, isTrue);
    expect(vm.name, 'Edit');
    expect(vm.surname, 'Me');
    expect(vm.challenges, ['Health']);

    expect(await vm.save(), isTrue);
    expect(repo.updatedId, '2730');
    expect(repo.updated!.fullName, 'Edit Me');
    expect(repo.created, isNull);
  });

  test('add and remove repeatable rows keep at least one', () {
    final vm = CasePaperFormViewModel(repository: _CapturingRepository());
    vm.addChallenge();
    expect(vm.challenges.length, 2);
    vm.removeChallenge(0);
    expect(vm.challenges.length, 1);
    vm.removeChallenge(0);
    expect(vm.challenges.length, 1);
  });

  test(
      'challenges, business names and mobile numbers each cap at 5, and '
      'removing one allows adding again', () {
    final vm = CasePaperFormViewModel(repository: _CapturingRepository());
    for (var i = 0; i < 10; i++) {
      vm.addChallenge();
      vm.addBusinessName();
      vm.addMobileNumber();
    }
    expect(vm.challenges.length, 5);
    expect(vm.businessNames.length, 5);
    expect(vm.mobileNumbers.length, 5);

    vm.removeChallenge(0);
    expect(vm.challenges.length, 4);
    vm.addChallenge();
    expect(vm.challenges.length, 5);
    vm.addChallenge();
    expect(vm.challenges.length, 5);
  });
}
