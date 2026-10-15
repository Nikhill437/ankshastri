import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import 'package:respix/respix.dart';
import '../core/locator.dart';
import '../data/models/generated_report.dart';
import '../theme/app_theme.dart';
import '../widgets/pdf_zoom.dart';

/// Streams and displays a generated report's PDF from
/// `/reports/generate/{type}/{id}?action=view&output=stream`.
class ReportPdfViewerScreen extends StatelessWidget {
  const ReportPdfViewerScreen({super.key, required this.report});
  final GeneratedReport report;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
            style: TextStyle(
                fontSize: 16.sp(context),
                fontWeight: FontWeight.w700,
                color: Colors.white),
          ),
        ),
      ),
      body: PdfPreview.builder(
        pdfPreviewPageDecoration: const BoxDecoration(color: Colors.white),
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
        pagesBuilder: zoomablePdfPages,
        loadingWidget: const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
        onError: (context, error) => Center(
          child: Padding(
            padding: EdgeInsets.all(24.sp(context)),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.error_outline, size: 40.sp(context), color: Colors.redAccent),
                SizedBox(height: 12.sp(context)),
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
