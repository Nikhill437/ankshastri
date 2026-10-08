import 'package:flutter_test/flutter_test.dart';

import 'package:ankshastri/data/models/app_user.dart';
import 'package:ankshastri/data/models/dashboard_data.dart' show ReportKind;
import 'package:ankshastri/data/models/paged_result.dart';
import 'package:ankshastri/data/models/picked_image.dart';
import 'package:ankshastri/data/models/purchase_record.dart';
import 'package:ankshastri/data/repositories/purchase_repository.dart';
import 'package:ankshastri/data/repositories/user_repository.dart';
import 'package:ankshastri/viewmodels/purchase_form_view_model.dart';

class _FakeUserRepository implements UserRepository {
  _FakeUserRepository(this.users);
  final List<AppUser> users;

  @override
  Future<PagedResult<AppUser>> getUsers({int page = 1, int limit = 20}) async =>
      PagedResult(items: users, page: 1, totalPages: 1, totalRecords: users.length);

  @override
  Future<AppUser> addUser(
    AppUser user, {
    PickedImage? photo,
    PickedImage? logo,
    PickedImage? coverImage,
  }) async =>
      user;

  @override
  Future<AppUser> updateUser(
    AppUser user, {
    PickedImage? photo,
    PickedImage? logo,
    PickedImage? coverImage,
  }) async =>
      user;
}

class _FakePurchaseRepository implements PurchaseRepository {
  _FakePurchaseRepository({this.fail = false});
  final bool fail;
  int? capturedUserId;
  DateTime? capturedDate;
  List<PurchaseReportItem>? capturedItems;

  @override
  Future<PagedResult<PurchaseRecord>> getPurchases({
    int page = 1,
    int limit = 20,
  }) async =>
      const PagedResult(items: [], page: 1, totalPages: 1, totalRecords: 0);

  @override
  Future<PurchaseRecord> createPurchase({
    required int userId,
    String? studentName,
    DateTime? date,
    List<PurchaseReportItem> items = const [],
  }) async {
    if (fail) throw Exception('server error');
    capturedUserId = userId;
    capturedDate = date;
    capturedItems = items;
    return PurchaseRecord(
      purchaseNo: 'FY/2021-22/999',
      date: date ?? DateTime.now(),
      userId: userId,
      studentName: studentName,
      items: items,
    );
  }
}

AppUser _user(String id, String name) => AppUser(
      id: id,
      name: name,
      email: '$name@test.com',
      role: UserRole.member,
      isActive: true,
      joinedOn: DateTime(2025, 1, 1),password: ''
    );

void main() {
  test('loadStudents populates students from the user repository', () async {
    final vm = PurchaseFormViewModel(
      purchaseRepository: _FakePurchaseRepository(),
      userRepository: _FakeUserRepository([_user('392', 'Asha')]),
    );

    await vm.loadStudents();

    expect(vm.isLoadingStudents, isFalse);
    expect(vm.students.single.name, 'Asha');
  });

  test('save fails validation without a student or any report item', () async {
    final vm = PurchaseFormViewModel(
      purchaseRepository: _FakePurchaseRepository(),
      userRepository: _FakeUserRepository(const []),
    );

    expect(await vm.save(), isFalse);
    expect(vm.errorMessage, 'Select a student.');

    vm.setStudent(_user('392', 'Asha'));
    expect(await vm.save(), isFalse);
    expect(vm.errorMessage, 'Add at least one report.');
  });

  test('save sends the student id, date and items to the repository',
      () async {
    final repo = _FakePurchaseRepository();
    final vm = PurchaseFormViewModel(
      purchaseRepository: repo,
      userRepository: _FakeUserRepository(const []),
    );
    final date = DateTime(2026, 9, 20);

    vm.setStudent(_user('392', 'Asha'));
    vm.setDate(date);
    vm.addItem(const PurchaseReportItem(kind: ReportKind.main, quantity: 3));

    final ok = await vm.save();

    expect(ok, isTrue);
    expect(repo.capturedUserId, 392);
    expect(repo.capturedDate, date);
    expect(repo.capturedItems!.single.quantity, 3);
    expect(vm.created!.purchaseNo, 'FY/2021-22/999');
  });

  test('save surfaces the repository error and does not set created',
      () async {
    final vm = PurchaseFormViewModel(
      purchaseRepository: _FakePurchaseRepository(fail: true),
      userRepository: _FakeUserRepository(const []),
    );
    vm.setStudent(_user('392', 'Asha'));
    vm.addItem(const PurchaseReportItem(kind: ReportKind.mobile, quantity: 1));

    expect(await vm.save(), isFalse);
    expect(vm.hasError, isTrue);
    expect(vm.created, isNull);
  });

  test('save fails when the selected student id is not numeric', () async {
    final vm = PurchaseFormViewModel(
      purchaseRepository: _FakePurchaseRepository(),
      userRepository: _FakeUserRepository(const []),
    );
    vm.setStudent(_user('not-a-number', 'Asha'));
    vm.addItem(const PurchaseReportItem(kind: ReportKind.mini, quantity: 1));

    expect(await vm.save(), isFalse);
    expect(vm.errorMessage, 'Selected student has an invalid id.');
  });

  test('addItem / updateItem / removeItem mutate the items list', () {
    final vm = PurchaseFormViewModel(
      purchaseRepository: _FakePurchaseRepository(),
      userRepository: _FakeUserRepository(const []),
    );

    vm.addItem(const PurchaseReportItem(kind: ReportKind.casePaper, quantity: 1));
    expect(vm.items.single.quantity, 1);

    vm.updateItem(0, const PurchaseReportItem(kind: ReportKind.casePaper, quantity: 5));
    expect(vm.items.single.quantity, 5);

    vm.removeItem(0);
    expect(vm.items, isEmpty);
  });
}
