import 'package:printing/printing.dart';

import '../data/models/generated_report.dart';
import 'locator.dart';

/// Fetches a generated report's PDF (same request "View" uses) and hands it
/// to the OS's native Share sheet, so the user picks where it goes —
/// Downloads, Drive, WhatsApp, etc.
///
/// This deliberately avoids a background download manager
/// (`flutter_downloader`/Android `WorkManager`): on real devices, OEM
/// battery optimizers (Xiaomi, Oppo, Vivo, Samsung, ...) routinely kill or
/// delay background work before it finishes, with no error surfaced to the
/// app — which is exactly what made that approach unreliable for testers.
/// A foreground fetch + share sheet has no background step to get killed,
/// and needs no storage permission at all.
class ReportFileDownloader {
  ReportFileDownloader._();

  /// Fetches the PDF and opens the native Share sheet. Returns `true` if the
  /// user completed a share action (platform-dependent — not all platforms
  /// report this back accurately).
  static Future<bool> download(GeneratedReport report) async {
    final bytes = await Locator.reportRepository.fetchReportPdf(report);
    final client = report.clientName.trim().replaceAll(RegExp(r'\s+'), '_');
    final kind = report.kind.label.replaceAll(RegExp(r'\s+'), '_');
    final fileName = '${client}_$kind.pdf';
    return Printing.sharePdf(bytes: bytes, filename: fileName);
  }
}
