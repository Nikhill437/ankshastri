import 'package:flutter_test/flutter_test.dart';

import 'package:ankshastri/data/models/dashboard_data.dart' show ReportKind;
import 'package:ankshastri/data/models/paged_result.dart';
import 'package:ankshastri/data/models/purchase_record.dart';
import 'package:ankshastri/data/repositories/purchase_repository.dart';
import 'package:ankshastri/viewmodels/purchase_view_model.dart';

class _FakePurchaseRepository implements PurchaseRepository {
  _FakePurchaseRepository(this.records, {this.fail = false});
  final List<PurchaseRecord> records;
  final bool fail;

  @override
  Future<PagedResult<PurchaseRecord>> getPurchases({
    int page = 1,
    int limit = 20,
  }) async =>
      PagedResult(
        items: records,
        page: 1,
        totalPages: 1,
        totalRecords: records.length,
      );

  @override
  Future<PurchaseRecord> createPurchase({
    required int userId,
    String? studentName,
    DateTime? date,
    List<PurchaseReportItem> items = const [],
  }) async {
    if (fail) throw Exception('server error');
    return PurchaseRecord(
      purchaseNo: 'FY/2021-22/999',
      date: date ?? DateTime(2026, 9, 1),
      userId: userId,
      studentName: studentName,
      items: items,
    );
  }
}

PurchaseRecord _record(String no, int userId) => PurchaseRecord(
      purchaseNo: no,
      date: DateTime(2026, 1, 1),
      userId: userId,
    );

void main() {
  test('load exposes the purchase list', () async {
    final vm = PurchaseViewModel(
      repository: _FakePurchaseRepository(
        [_record('FY/2021-22/330', 318), _record('FY/2021-22/329', 319)],
      ),
    );
    await vm.load();

    expect(vm.isSuccess, isTrue);
    expect(vm.count, 2);
    expect(vm.purchases.first.purchaseNo, 'FY/2021-22/330');
  });

  test('dateLabel formats as yyyy-MM-dd', () {
    expect(_record('x', 1).dateLabel, '2026-01-01');
  });

  test('createPurchase prepends the new row and stays in success', () async {
    final vm = PurchaseViewModel(
      repository: _FakePurchaseRepository([_record('FY/2021-22/330', 318)]),
    );
    await vm.load();

    final created =
        await vm.createPurchase(userId: 401, studentName: 'Asha');
    expect(created, isNotNull);
    expect(vm.count, 2);
    expect(vm.purchases.first.purchaseNo, 'FY/2021-22/999');
    expect(vm.purchases.first.userId, 401);
    expect(vm.isSuccess, isTrue);
  });

  test('createPurchase failure surfaces createError, keeps the list', () async {
    final vm = PurchaseViewModel(
      repository: _FakePurchaseRepository(
        [_record('FY/2021-22/330', 318)],
        fail: true,
      ),
    );
    await vm.load();

    final created = await vm.createPurchase(userId: 401);
    expect(created, isNull);
    expect(vm.createError, isNotNull);
    expect(vm.count, 1);
  });

  test('applyCreatedPurchase prepends a purchase created via the form screen',
      () async {
    final vm = PurchaseViewModel(
      repository: _FakePurchaseRepository([_record('FY/2021-22/330', 318)]),
    );
    await vm.load();

    vm.applyCreatedPurchase(
      PurchaseRecord(
        purchaseNo: 'FY/2021-22/331',
        date: DateTime(2026, 9, 2),
        userId: 402,
        studentName: 'Bala',
        items: const [
          PurchaseReportItem(kind: ReportKind.mini, quantity: 2),
        ],
      ),
    );

    expect(vm.count, 2);
    expect(vm.purchases.first.purchaseNo, 'FY/2021-22/331');
    expect(vm.purchases.first.items.single.quantity, 2);
  });
}
