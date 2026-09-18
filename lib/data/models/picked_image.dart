import 'dart:typed_data';

/// An image chosen from the gallery/camera, held in memory until the form is
/// saved. Reading bytes eagerly (rather than keeping the picker's `XFile`)
/// keeps the repository layer platform-agnostic — no `dart:io` needed to
/// upload it.
class PickedImage {
  const PickedImage({required this.bytes, required this.filename});

  final Uint8List bytes;
  final String filename;
}
