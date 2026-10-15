import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';

/// A stable, platform-appropriate device identifier — never the MAC address.
///
/// * Android: `ANDROID_ID`, via [AndroidDeviceInfo.id] — stable for the app's
///   lifetime on the device, resets on factory reset.
/// * iOS: [IosDeviceInfo.identifierForVendor] — stable across app updates,
///   resets if every app from this vendor is uninstalled.
///
/// Returns `''` on any other platform or if the identifier can't be read.
Future<String> currentDeviceId() async {
  try {
    final plugin = DeviceInfoPlugin();
    if (Platform.isAndroid) {
      final info = await plugin.androidInfo;
      return info.id;
    }
    if (Platform.isIOS) {
      final info = await plugin.iosInfo;
      return info.identifierForVendor ?? '';
    }
  } catch (_) {
    // Fall through to '' — login should still proceed and let the backend
    // decide how to treat a missing device id.
  }
  return '';
}
