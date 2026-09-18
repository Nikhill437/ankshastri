import 'package:dio/dio.dart';

import '../../core/network/api_config.dart';
import '../models/paged_result.dart';
import '../models/purchase_record.dart';

/// Data-source contract for the Report Purchase list (Modules › Purchase).
abstract class PurchaseRepository {
  Future<PagedResult<PurchaseRecord>> getPurchases({int page = 1, int limit = 20});

  /// Records a new report purchase and returns the stored row (with its
  /// auto-generated, unique purchase number).
  Future<PurchaseRecord> createPurchase({
    required int userId,
    String? studentName,
    DateTime? date,
    List<PurchaseReportItem> items = const [],
  });
}

/// Fake purchase ledger with an artificial delay. `createPurchase` prepends a
/// new row with the next running number.
class InMemoryPurchaseRepository implements PurchaseRepository {
  final List<PurchaseRecord> _purchases = List<PurchaseRecord>.of(_seed);
  int _nextNumber = 331;

  @override
  Future<PagedResult<PurchaseRecord>> getPurchases({
    int page = 1,
    int limit = 20,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    return PagedResult(
      items: List<PurchaseRecord>.unmodifiable(_purchases),
      page: 1,
      totalPages: 1,
      totalRecords: _purchases.length,
    );
  }

  @override
  Future<PurchaseRecord> createPurchase({
    required int userId,
    String? studentName,
    DateTime? date,
    List<PurchaseReportItem> items = const [],
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 800));
    final record = PurchaseRecord(
      purchaseNo: 'FY/2021-22/${_nextNumber++}',
      date: date ?? DateTime.now(),
      userId: userId,
      studentName: (studentName != null && studentName.trim().isNotEmpty)
          ? studentName.trim()
          : null,
      items: items,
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

/// Talks to `/purchase/list` with Dio.
///
/// `createPurchase` has no real endpoint yet, so it still delegates to an
/// in-memory fallback — a new purchase is only reflected locally (via
/// [PurchaseViewModel.createPurchase]) until a real create API exists.
class ApiPurchaseRepository implements PurchaseRepository {
  ApiPurchaseRepository({required this.dio});

  final Dio dio;
  final InMemoryPurchaseRepository _fallback = InMemoryPurchaseRepository();

  @override
  Future<PagedResult<PurchaseRecord>> getPurchases({
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final response = await dio.post<Map<String, dynamic>>(
        ApiConfig.purchaseList,
        queryParameters: {'page': page, 'limit': limit},
      );
      final body = response.data ?? const {};
      final rows = (body['data'] as List?) ?? const [];

      final items = rows
          .cast<Map<String, dynamic>>()
          .map(PurchaseRecord.fromApiJson)
          .whereType<PurchaseRecord>()
          .toList();

      return PagedResult.fromApiBody(
        body: body,
        items: items,
        requestedPage: page,
        requestedLimit: limit,
      );
    } on DioException catch (e) {
      throw Exception(_messageFor(e));
    }
  }

  @override
  Future<PurchaseRecord> createPurchase({
    required int userId,
    String? studentName,
    DateTime? date,
    List<PurchaseReportItem> items = const [],
  }) =>
      _fallback.createPurchase(
        userId: userId,
        studentName: studentName,
        date: date,
        items: items,
      );

  String _messageFor(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'The server took too long to respond. Try again.';
      case DioExceptionType.connectionError:
        return 'Could not reach the server. Check your connection.';
      case DioExceptionType.badResponse:
        final code = e.response?.statusCode;
        final serverMsg = (e.response?.data is Map)
            ? (e.response!.data['message'] as String?)
            : null;
        return serverMsg ?? 'Could not load purchases (error $code).';
      default:
        return 'Something went wrong. Please try again.';
    }
  }
}
