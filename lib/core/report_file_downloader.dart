import 'dart:io';

import 'package:flutter_downloader/flutter_downloader.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

import '../data/models/generated_report.dart';
import 'locator.dart';
import 'network/api_config.dart';

/// Hands a generated report's PDF to Android's native Download Manager
/// (`flutter_downloader`), so it lands in the device's public Downloads
/// folder with its own progress notification — not just saved somewhere
/// inside this app's sandbox.
class ReportFileDownloader {
  ReportFileDownloader._();

  /// Requests storage permission, then enqueues the download. Returns the
  /// `flutter_downloader` task id. Throws if permission is refused.
  static Future<String?> download(GeneratedReport report) async {
    if (Platform.isAndroid && !await _ensureStoragePermission()) {
      throw Exception(
        'Storage permission is required to download reports. '
        'Please allow it in Settings.',
      );
    }

    // Android 13+ only needs this to *show* the progress notification; a
    // refusal shouldn't block the download itself.
    if (Platform.isAndroid) {
      await Permission.notification.request();
    }

    final dir = await _downloadsDirectory();
    final token = Locator.tokenStorage.accessToken;
    final path =
        ApiConfig.reportStreamPath(report.kind.apiRecordType, report.id);
    final url = '${ApiConfig.baseUrl}$path?action=download&output=stream';
    final fileName =
        '${report.title.replaceAll(RegExp(r'\s+'), '_')}-${report.id}.pdf';

    return FlutterDownloader.enqueue(
      url: url,
      headers: {
        if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
      },
      savedDir: dir.path,
      fileName: fileName,
      showNotification: true,
      openFileFromNotification: true,
      // Without this, flutter_downloader falls back to a raw file write on
      // Android 10+ (API 29+), which scoped storage silently blocks — no
      // error, no permission prompt, the file just never appears. With it,
      // the plugin uses MediaStore.Downloads on API 29+ (no permission
      // needed at all there) and only falls back to savedDir + the legacy
      // WRITE_EXTERNAL_STORAGE permission below that.
      saveInPublicStorage: true,
    );
  }

  static Future<bool> _ensureStoragePermission() async {
    final status = await Permission.storage.request();
    // Android 13+ doesn't grant (or need) the legacy storage permission for
    // writing to the public Downloads folder, so `permission_handler` often
    // reports it as neither granted nor denied there — only treat an
    // explicit denial as a hard stop.
    return !status.isDenied && !status.isPermanentlyDenied;
  }

  static Future<Directory> _downloadsDirectory() async {
    if (Platform.isAndroid) {
      final dir = Directory('/storage/emulated/0/Download');
      if (!await dir.exists()) {
        await dir.create(recursive: true);
      }
      return dir;
    }
    // iOS: flutter_downloader only supports saving to the app's own
    // documents directory there — there's no shared "Downloads" folder to
    // target.
    return getApplicationDocumentsDirectory();
  }
}
