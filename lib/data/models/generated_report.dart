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
}
