import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import '../core/locator.dart';
import '../data/models/generated_report.dart';
import '../theme/app_theme.dart';

/// Streams and displays a generated report's PDF from
/// `/reports/generate/{type}/{id}?action=view&output=stream`.
class ReportPdfViewerScreen extends StatelessWidget {
  const ReportPdfViewerScreen({super.key, required this.report});
  final GeneratedReport report;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leadingWidth: 78,
        leading: TextButton(
          onPressed: () => Navigator.of(context).maybePop(),
          child: const Text('Close', style: TextStyle(color: Colors.black)),
        ),
        title: Text(
          report.title,
          style: const TextStyle(color: Colors.black, fontWeight: FontWeight.w700),
        ),
      ),
      body: PdfPreview(
        build: (format) => Locator.reportRepository.fetchReportPdf(report),
        canChangeOrientation: false,
        canChangePageFormat: false,
        canDebug: false,
        pdfFileName: '${report.title}-${report.id}.pdf',
        loadingWidget: const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
        onError: (context, error) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, size: 40, color: Colors.redAccent),
                const SizedBox(height: 12),
                Text(
                  'Could not load this report.\n$error',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.black87),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
