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
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: ShaderMask(
              shaderCallback: (r) => AppColors.primaryGradient.createShader(r),
          child: Text(
            report.title,
            style: const TextStyle(
                fontWeight: FontWeight.w700, color: Colors.white),
          ),
        ),
      ),
      body: PdfPreview(
        pdfPreviewPageDecoration: BoxDecoration(color: Colors.white),
        actionBarTheme: const PdfActionBarTheme(
          backgroundColor: Colors.white,
          iconColor: Colors.black87,
        ),
        build: (format) => Locator.reportRepository.fetchReportPdf(report),
        allowPrinting: false,
        allowSharing: false,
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
