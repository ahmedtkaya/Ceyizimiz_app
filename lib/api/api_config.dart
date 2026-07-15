import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;

const _override = String.fromEnvironment('API_BASE_URL');

/// Geliştirme varsayılanları: iOS simülatörü/masaüstü 127.0.0.1, Android
/// emülatörü host makineye 10.0.2.2 üzerinden ulaşır. Fiziksel cihazda
/// `flutter run --dart-define=API_BASE_URL=http://<LAN-IP>:8000/api/v1`.
String get apiBaseUrl {
  if (_override.isNotEmpty) return _override;
  if (kIsWeb) return 'http://89.47.113.79/v1';
  if (Platform.isAndroid) return 'http://89.47.113.79/api/v1';
  return 'http://89.47.113.79/api/v1';
  //'http://89.47.113.79/api/v1'
}
