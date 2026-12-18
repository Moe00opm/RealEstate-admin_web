import 'dart:convert';
import 'package:http/http.dart' as http;

const String apiBase =
    String.fromEnvironment('API_BASE', defaultValue: 'http://localhost:8080');

class ApiError implements Exception {
  final int status;
  final String message;
  ApiError(this.status, this.message);
  @override
  String toString() => message;
}

/// Token lives in memory only: closing the tab signs the admin out.
class Api {
  static String? token;
  static Map<String, dynamic>? user;

  static Map<String, String> get _h => {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      };

  static dynamic _handle(http.Response r) {
    dynamic b;
    try {
      b = r.body.isEmpty ? null : json.decode(utf8.decode(r.bodyBytes));
    } catch (_) {}
    if (r.statusCode >= 200 && r.statusCode < 300) return b;
    throw ApiError(r.statusCode, b is Map ? (b['message'] ?? 'Error ${r.statusCode}').toString() : 'Error ${r.statusCode}');
  }

  static Future<dynamic> get(String p) async =>
      _handle(await http.get(Uri.parse('$apiBase$p'), headers: _h).timeout(const Duration(seconds: 20)));
  static Future<dynamic> post(String p, [Object? body]) async => _handle(await http
      .post(Uri.parse('$apiBase$p'), headers: _h, body: json.encode(body ?? {}))
      .timeout(const Duration(seconds: 30)));
  static Future<dynamic> delete(String p) async =>
      _handle(await http.delete(Uri.parse('$apiBase$p'), headers: _h).timeout(const Duration(seconds: 20)));

  static Future<void> login(String email, String password) async {
    final d = await post('/api/auth/login', {'email': email, 'password': password});
    if (d['user']['role'] != 'admin') {
      throw ApiError(403, 'This account is not an admin');
    }
    token = d['token'];
    user = Map<String, dynamic>.from(d['user']);
  }

  static void logout() {
    token = null;
    user = null;
  }
}
