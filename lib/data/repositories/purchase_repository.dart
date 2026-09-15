import '../models/purchase_record.dart';

/// Data-source contract for the Report Purchase list (Modules › Purchase).
abstract class PurchaseRepository {
  Future<List<PurchaseRecord>> getPurchases();

  /// Records a new report purchase and returns the stored row (with its number).
  Future<PurchaseRecord> createPurchase({
    required int userId,
    String? studentName,
  });
}

/// Fake purchase ledger with an artificial delay. `createPurchase` prepends a
/// new row with the next running number.
class InMemoryPurchaseRepository implements PurchaseRepository {
  final List<PurchaseRecord> _purchases = List<PurchaseRecord>.of(_seed);
  int _nextNumber = 331;

  @override
  Future<List<PurchaseRecord>> getPurchases() async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    return List<PurchaseRecord>.unmodifiable(_purchases);
  }

  @override
  Future<PurchaseRecord> createPurchase({
    required int userId,
    String? studentName,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 800));
    final record = PurchaseRecord(
      purchaseNo: 'FY/2021-22/${_nextNumber++}',
      date: DateTime.now(),
      userId: userId,
      studentName: (studentName != null && studentName.trim().isNotEmpty)
          ? studentName.trim()
          : null,
    );
    _purchases.insert(0, record);
    return record;
  }

  static final List<PurchaseRecord> _seed = [
    PurchaseRecord(
        purchaseNo: 'FY/2021-22/330',
        date: DateTime(2026, 8, 8),
        userId: 318),
    PurchaseRecord(
        purchaseNo: 'FY/2021-22/329',
        date: DateTime(2026, 7, 15),
        userId: 318),
    PurchaseRecord(
        purchaseNo: 'FY/2021-22/328',
        date: DateTime(2026, 6, 15),
        userId: 318),
    PurchaseRecord(
        purchaseNo: 'FY/2021-22/327',
        date: DateTime(2026, 5, 31),
        userId: 319),
    PurchaseRecord(
        purchaseNo: 'FY/2021-22/326',
        date: DateTime(2026, 5, 21),
        userId: 318),
    PurchaseRecord(
        purchaseNo: 'FY/2021-22/324',
        date: DateTime(2026, 5, 1),
        userId: 392),
    PurchaseRecord(
        purchaseNo: 'FY/2021-22/323',
        date: DateTime(2026, 5, 1),
        userId: 374),
    PurchaseRecord(
        purchaseNo: 'FY/2021-22/322',
        date: DateTime(2026, 4, 12),
        userId: 374),
    PurchaseRecord(
        purchaseNo: 'FY/2021-22/321',
        date: DateTime(2026, 4, 12),
        userId: 318),
    PurchaseRecord(
        purchaseNo: 'FY/2021-22/320',
        date: DateTime(2026, 2, 28),
        userId: 318),
    PurchaseRecord(
        purchaseNo: 'FY/2021-22/319',
        date: DateTime(2026, 2, 27),
        userId: 392),
    PurchaseRecord(
        purchaseNo: 'FY/2021-22/318',
        date: DateTime(2026, 2, 9),
        userId: 318),
    PurchaseRecord(
        purchaseNo: 'FY/2021-22/317',
        date: DateTime(2026, 1, 21),
        userId: 374),
    PurchaseRecord(
        purchaseNo: 'FY/2021-22/314',
        date: DateTime(2026, 1, 20),
        userId: 345),
  ];
}
