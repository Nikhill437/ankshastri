import 'dashboard_data.dart';

export 'dashboard_data.dart' show ReportKind;

extension ReportKindLabel on ReportKind {
  String get label => switch (this) {
        ReportKind.casePaper => 'Case Paper',
        ReportKind.mobile => 'Mobile Report',
        ReportKind.mini => 'Mini Report',
        ReportKind.main => 'Main Report',
      };
}

extension ReportKindRecordType on ReportKind {
  /// Matches the `record_type` values the backend uses — both what
  /// `/reports/list` returns (see [GeneratedReport.fromApiJson]) and what the
  /// `/reports/*-paper` create endpoints and `/reports/generate/*` streaming
  /// endpoint expect.
  String get apiRecordType => switch (this) {
        ReportKind.casePaper => 'casepaper',
        ReportKind.mobile => 'mobile_report',
        ReportKind.mini => 'mini_report',
        ReportKind.main => 'main_report',
      };
}

enum ReportStatus { queued, processing, ready, delivered }

extension ReportStatusLabel on ReportStatus {
  String get label => switch (this) {
        ReportStatus.queued => 'Queued',
        ReportStatus.processing => 'Processing',
        ReportStatus.ready => 'Ready',
        ReportStatus.delivered => 'Delivered',
      };
}

/// One report produced by the Generate Reports module.
class GeneratedReport {
  const GeneratedReport({
    required this.id,
    required this.kind,
    required this.clientName,
    required this.createdOn,
    required this.status,
    required this.pages,
  });

  final String id;
  final ReportKind kind;
  final String clientName;
  final DateTime createdOn;
  final ReportStatus status;
  final int pages;

  String get title => kind.label;

  GeneratedReport copyWith({ReportStatus? status}) => GeneratedReport(
        id: id,
        kind: kind,
        clientName: clientName,
        createdOn: createdOn,
        status: status ?? this.status,
        pages: pages,
      );

  /// Parses one row of the `/reports/list` response. Returns `null` for a
  /// soft-deleted row (`status: "delete"`) or an unrecognised `record_type`, so
  /// the repository can filter those out.
  static GeneratedReport? fromApiJson(Map<String, dynamic> json) {
    if (json['status'] == 'delete') return null;

    final kind = _kindFromRecordType(json['record_type'] as String?);
    if (kind == null) return null;

    final name = [
      json['first_name'],
      json['middle_name'],
      json['last_name'],
    ].whereType<String>().map((p) => p.trim()).where((p) => p.isNotEmpty).join(' ');

    final createdOn = DateTime.tryParse(json['report_date'] as String? ?? '') ??
        DateTime.tryParse(json['created_date'] as String? ?? '') ??
        DateTime.now();

    return GeneratedReport(
      id: '${json['case_id']}',
      kind: kind,
      clientName: name.isEmpty ? 'Unnamed client' : name,
      createdOn: createdOn,
      // The API doesn't return a production-progress state, only a record
      // status (active/delete); treat every non-deleted row as ready.
      status: ReportStatus.ready,
      pages: 0,
    );
  }

  static ReportKind? _kindFromRecordType(String? recordType) {
    for (final kind in ReportKind.values) {
      if (kind.apiRecordType == recordType) return kind;
    }
    return null;
  }
}
