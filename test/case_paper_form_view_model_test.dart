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
}

void main() {
  test('requires name, surname, dob and at least one challenge', () async {
    final repo = _CapturingRepository();
    final vm = CasePaperFormViewModel(repository: repo);

    expect(await vm.save(), isFalse);
    vm.setName('Asha');
    vm.setSurname('Rao');
    expect(await vm.save(), isFalse); // no dob
    vm.setDateOfBirth(DateTime(1994, 3, 21));
    expect(await vm.save(), isFalse); // no challenge

    vm.setChallenge(0, 'Health');
    expect(await vm.save(), isTrue);
    expect(repo.created!.fullName, 'Asha Rao');
    expect(repo.created!.challenges, ['Health']);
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
    vm.setChallenge(0, 'Health');
    vm.setMobileNumber(0, '12345');

    expect(await vm.save(), isFalse);
    expect(vm.errorMessage, contains('10 digit'));

    vm.setMobileNumber(0, '9876543210');
    expect(await vm.save(), isTrue);
    expect(repo.created!.mobileNumbers, ['9876543210']);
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
}
