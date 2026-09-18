import 'dashboard_data.dart' show ReportKind;

/// One report type + quantity line item within a purchase, added via the
/// "Add Report" sheet on the New Report Purchase screen.
class PurchaseReportItem {
  const PurchaseReportItem({required this.kind, required this.quantity});

  final ReportKind kind;
  final int quantity;
}

/// One row in the Report Purchase list (Modules › Purchase).
class PurchaseRecord {
  const PurchaseRecord({
    required this.purchaseNo,
    required this.date,
    required this.userId,
    this.studentName,
    this.items = const [],
  });

  final String purchaseNo;
  final DateTime date;
  final String? studentName;
  final int userId;

  /// Report items added when this purchase was created. Empty for rows
  /// loaded from `/purchase/list`, which doesn't return a line-item breakdown.
  final List<PurchaseReportItem> items;

  /// `yyyy-MM-dd`, matching the platform's list.
  String get dateLabel =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  factory PurchaseRecord.fromJson(Map<String, dynamic> json) => PurchaseRecord(
        purchaseNo: json['purchaseNo'] as String,
        date: DateTime.parse(json['date'] as String),
        studentName: json['studentName'] as String?,
        userId: json['userId'] as int,
      );

  /// Parses one row of the `/purchase/list` response. Returns `null` for a
  /// soft-deleted row (`status` other than `"active"`).
  static PurchaseRecord? fromApiJson(Map<String, dynamic> json) {
    if (json['status'] != 'active') return null;

    final date = DateTime.tryParse(json['purchase_date'] as String? ?? '') ??
        DateTime.tryParse(json['created_date'] as String? ?? '') ??
        DateTime.now();

    return PurchaseRecord(
      purchaseNo: json['purchase_number'] as String? ?? '',
      date: date,
      userId: json['user_id'] as int? ?? 0,
      studentName: json['username'] as String?,
    );
  }
}
