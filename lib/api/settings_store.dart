import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Cihazda yerel olarak saklanan kullanıcı tercihleri (tema vb.).
/// `TokenStore` ile aynı enjeksiyon deseni: testlerde sahte storage geçilebilir
/// ya da alt sınıflandırılıp metotlar override edilebilir.
class SettingsStore {
  SettingsStore({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  static const _kDarkMode = 'dark_mode';

  final FlutterSecureStorage _storage;

  bool _dark = false;

  bool get isDark => _dark;

  Future<void> load() async {
    _dark = (await _storage.read(key: _kDarkMode)) == '1';
  }

  Future<void> save(bool value) async {
    _dark = value;
    await _storage.write(key: _kDarkMode, value: value ? '1' : '0');
  }
}
