import 'package:flutter/material.dart';
import 'package:photo_view/photo_view.dart';
import 'package:photo_view/photo_view_gallery.dart';
import 'package:printing/printing.dart';

/// A [CustomPdfPagesBuilder] for [PdfPreview.builder] that renders pages in a
/// [PhotoViewGallery] — swipe vertically between pages, pinch or double-tap
/// to zoom each one individually. A hand-rolled `InteractiveViewer` clamps
/// scale and pan independently, so zooming back out can leave scale at
/// minimum while a stale pan offset keeps the page looking shifted/cropped.
/// [PhotoView] is built specifically for this and resets scale and pan
/// together, so zooming out always lands back on the full, uncropped page.
Widget zoomablePdfPages(BuildContext context, List<PdfPreviewPageData> pages) {
  return PhotoViewGallery.builder(
    scrollDirection: Axis.vertical,
    itemCount: pages.length,
    backgroundDecoration: const BoxDecoration(color: Colors.white),
    builder: (context, index) {
      final page = pages[index];
      return PhotoViewGalleryPageOptions(
        imageProvider: page.image,
        minScale: PhotoViewComputedScale.contained,
        initialScale: PhotoViewComputedScale.contained,
        maxScale: PhotoViewComputedScale.contained * 5,
      );
    },
  );
}
