import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';

/// "Samsung SM-A515F", "iPhone 15", "Chrome"; null if unknown.
Future<String?> readDeviceName() async {
  try {
    final info = DeviceInfoPlugin();
    if (kIsWeb) return (await info.webBrowserInfo).browserName.name;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        final a = await info.androidInfo;
        return '${a.manufacturer} ${a.model}'.trim();
      case TargetPlatform.iOS:
        final i = await info.iosInfo;
        return i.utsname.machine;
      default:
        return null;
    }
  } catch (_) {
    return null;
  }
}
