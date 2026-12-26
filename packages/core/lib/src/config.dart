import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'models.dart';

/// What differs between the apps.
class AppConfig {
  const AppConfig({required this.role, required this.appName, required this.seedColor, required this.apiBaseUrl});

  /// The role this app logs in and signs up with.
  final UserRole role;
  final String appName;
  final Color seedColor;
  final String apiBaseUrl;

  /// --dart-define=API_URL=https://... ; otherwise the local API (`dotnet run`, port 5176).
  /// The Android emulator reaches the host machine at 10.0.2.2.
  static String defaultApiBaseUrl() {
    const fromEnv = String.fromEnvironment('API_URL');
    if (fromEnv.isNotEmpty) return fromEnv;
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) return 'http://10.0.2.2:5176';
    return 'http://localhost:5176';
  }
}
