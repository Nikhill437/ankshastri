/// One row in the Report Purchase list (Modules › Purchase).
class PurchaseRecord {
  const PurchaseRecord({
    required this.purchaseNo,
    required this.date,
    required this.userId,
    this.studentName,
  });

  final String purchaseNo;
  final DateTime date;
  final String? studentName;
  final int userId;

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
}
