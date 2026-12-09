import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'config.dart';

class ApiException implements Exception {
  final String message;
  final int? status;
  ApiException(this.message, [this.status]);
  @override
  String toString() => message;
}

/// Klien REST untuk backend Ayam Geprek Ratna Barokah.
class ApiClient {
  ApiClient({http.Client? client, this.baseUrl = kApiUrl}) : _http = client ?? http.Client();
  final http.Client _http;
  final String baseUrl;
  String? token;

  /// Dipanggil saat server membalas 401 (token kedaluwarsa / tidak valid).
  void Function()? onUnauthorized;

  Future<dynamic> get(String path) => _send('GET', path);
  Future<dynamic> post(String path, [Object? body]) => _send('POST', path, body);
  Future<dynamic> put(String path, Object? body) => _send('PUT', path, body);
  Future<dynamic> patch(String path, Object? body) => _send('PATCH', path, body);
  Future<dynamic> delete(String path) => _send('DELETE', path);

  Future<dynamic> _send(String method, String path, [Object? body]) async {
    final req = http.Request(method, Uri.parse('$baseUrl/api$path'));
    req.headers['Content-Type'] = 'application/json';
    if (token != null) req.headers['Authorization'] = 'Bearer $token';
    if (body != null) req.body = jsonEncode(body);

    http.Response res;
    try {
      res = await http.Response.fromStream(await _http.send(req).timeout(const Duration(seconds: 15)));
    } on TimeoutException {
      throw ApiException('Server tidak merespons. Periksa koneksi internet / alamat server.');
    } catch (_) {
      throw ApiException('Tidak dapat terhubung ke server ($baseUrl).');
    }

    dynamic data;
    try {
      data = res.body.isEmpty ? null : jsonDecode(utf8.decode(res.bodyBytes));
    } catch (_) {
      data = null;
    }
    if (res.statusCode == 401 && token != null) {
      onUnauthorized?.call();
    }
    if (res.statusCode >= 400) {
      final msg = (data is Map && data['error'] is String) ? data['error'] as String : 'Terjadi kesalahan (${res.statusCode})';
      throw ApiException(msg, res.statusCode);
    }
    return data;
  }
}
