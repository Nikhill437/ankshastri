import 'package:flutter/material.dart';
import 'package:printing/printing.dart';

/// A [CustomPdfPagesBuilder] for [PdfPreview.builder] that renders every page
/// inside a single [InteractiveViewer] instead of the package's default
/// ListView (which only zooms after a double-tap). Two-finger pinch zooms
/// in/out immediately, with one-finger drag panning/scrolling at any zoom
/// level.
Widget zoomablePdfPages(BuildContext context, List<PdfPreviewPageData> pages) {
  return LayoutBuilder(
    builder: (context, constraints) => InteractiveViewer(
      constrained: false,
      minScale: 1,
      maxScale: 5,
      child: SizedBox(
        width: constraints.maxWidth,
        child: Column(
          children: [
            for (final page in pages)
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                decoration: const BoxDecoration(color: Colors.white),
                child: AspectRatio(
                  aspectRatio: page.aspectRatio,
                  child: Image(image: page.image, fit: BoxFit.cover),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}
