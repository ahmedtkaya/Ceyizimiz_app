import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import 'api_config.dart';
import 'token_store.dart';

class ApiException implements Exception {
  final int? statusCode;
  final String message;
  ApiException(this.statusCode, this.message);

  @override
  String toString() => 'ApiException($statusCode): $message';
}

class ApiClient {
  ApiClient(
    this.tokens, {
    required this.onSessionExpired,
    http.Client? httpClient,
    String? baseUrl,
  })  : _http = httpClient ?? http.Client(),
        _baseUrl = baseUrl ?? apiBaseUrl;

  final TokenStore tokens;
  final void Function() onSessionExpired;
  final http.Client _http;
  final String _baseUrl;

  static const _timeout = Duration(seconds: 15);
  Future<bool>? _refreshing;

  Future<dynamic> get(String path, {Map<String, String>? query}) =>
      _send('GET', path, query: query);

  Future<dynamic> post(String path, {Object? body, bool auth = true}) =>
      _send('POST', path, body: body, auth: auth);

  Future<dynamic> patch(String path, {Object? body}) =>
      _send('PATCH', path, body: body);

  Future<dynamic> delete(String path, {Object? body}) =>
      _send('DELETE', path, body: body);

  Future<dynamic> _send(
    String method,
    String path, {
    Map<String, String>? query,
    Object? body,
    bool auth = true,
    bool retried = false,
  }) async {
    final uri = Uri.parse('$_baseUrl$path').replace(queryParameters: query);
    final headers = <String, String>{
      'Content-Type': 'application/json',
      if (auth && tokens.access != null)
        'Authorization': 'Bearer ${tokens.access}',
    };

    http.Response res;
    try {
      final req = http.Request(method, uri)..headers.addAll(headers);
      if (body != null) req.body = jsonEncode(body);
      res = await http.Response.fromStream(
        await _http.send(req).timeout(_timeout),
      );
    } on SocketException {
      throw ApiException(null, 'Sunucuya ulaşılamadı. Bağlantınızı kontrol edin.');
    } on http.ClientException {
      throw ApiException(null, 'Sunucuya ulaşılamadı. Bağlantınızı kontrol edin.');
    } on TimeoutException {
      throw ApiException(null, 'Sunucu yanıt vermedi. Tekrar deneyin.');
    }

    if (res.statusCode == 401 && auth && !retried) {
      final ok = await _refreshAccessToken();
      if (ok) {
        return _send(method, path,
            query: query, body: body, auth: auth, retried: true);
      }
      await tokens.clear();
      onSessionExpired();
      throw ApiException(401, 'Oturum süresi doldu. Tekrar giriş yapın.');
    }

    if (res.statusCode >= 200 && res.statusCode < 300) {
      if (res.statusCode == 204 || res.bodyBytes.isEmpty) return null;
      return jsonDecode(utf8.decode(res.bodyBytes));
    }

    throw ApiException(res.statusCode, _errorMessage(res));
  }

  /// Eşzamanlı 401'ler tek refresh isteğini paylaşır (single-flight).
  Future<bool> _refreshAccessToken() {
    final inFlight = _refreshing;
    if (inFlight != null) return inFlight;
    final future = _doRefresh().whenComplete(() => _refreshing = null);
    _refreshing = future;
    return future;
  }

  Future<bool> _doRefresh() async {
    final refresh = tokens.refresh;
    if (refresh == null) return false;
    try {
      final res = await _http
          .post(
            Uri.parse('$_baseUrl/auth/refresh'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'refresh_token': refresh}),
          )
          .timeout(_timeout);
      if (res.statusCode != 200) return false;
      final data = jsonDecode(utf8.decode(res.bodyBytes));
      await tokens.saveAccess(data['access_token'] as String);
      return true;
    } catch (_) {
      return false;
    }
  }

  String _errorMessage(http.Response res) {
    try {
      final data = jsonDecode(utf8.decode(res.bodyBytes));
      final detail = data is Map<String, dynamic> ? data['detail'] : null;
      if (detail is String && detail.isNotEmpty) return detail;
      if (detail is List) return 'Geçersiz veri gönderildi';
    } catch (_) {}
    return 'Bir şeyler ters gitti (${res.statusCode})';
  }
}
