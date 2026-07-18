import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kDebugMode, kIsWeb;

const _override = String.fromEnvironment('API_BASE_URL');

const _prodBaseUrl = 'http://89.47.113.79/api/v1';
const _prodWebBaseUrl = 'http://89.47.113.79/v1';

/// Debug'da simülatöre göre otomatik seçilir: iOS simülatörü/masaüstü/web
/// 127.0.0.1, Android emülatörü host makineye 10.0.2.2 üzerinden ulaşır.
/// Fiziksel cihazda:
/// `flutter run --dart-define=API_BASE_URL=http://<LAN-IP>:8000/api/v1`.
/// Release build'ler her zaman prod sunucuya gider.
String get apiBaseUrl {
  if (_override.isNotEmpty) return _override;
  if (kDebugMode) {
    if (!kIsWeb && Platform.isAndroid) return 'http://10.0.2.2:8000/api/v1';
    return 'http://127.0.0.1:8000/api/v1';
  }
  if (kIsWeb) return _prodWebBaseUrl;
  return _prodBaseUrl;
}
