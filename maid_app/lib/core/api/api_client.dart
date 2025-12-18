import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';

import '../constants.dart';
import '../storage/token_storage.dart';

class ApiClient {
  static const Duration _timeout = Duration(seconds: 20);

  static Future<Map<String, String>> _headers({bool auth = false}) async {
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    if (auth) {
      final token = await TokenStorage.getToken();
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }
    }
    return headers;
  }

  static Uri _buildUrl(String endpoint, [Map<String, dynamic>? query]) {
    final base = Uri.parse('${AppConstants.apiBaseUrl}$endpoint');
    if (query == null || query.isEmpty) return base;
    return base.replace(
      queryParameters: query.map((k, v) => MapEntry(k, v?.toString() ?? '')),
    );
  }

  static Future<http.Response> get(
    String endpoint, {
    Map<String, dynamic>? query,
    bool auth = false,
  }) async {
    final url = _buildUrl(endpoint, query);
    debugPrint('[Api] GET $url');
    return http.get(url, headers: await _headers(auth: auth)).timeout(_timeout);
  }

  static Future<http.Response> post(
    String endpoint, {
    Map<String, dynamic>? body,
    Map<String, dynamic>? query,
    bool auth = false,
  }) async {
    final url = _buildUrl(endpoint, query);
    debugPrint('[Api] POST $url body=$body');
    return http
        .post(
          url,
          headers: await _headers(auth: auth),
          body: jsonEncode(body ?? {}),
        )
        .timeout(_timeout);
  }

  static Future<http.Response> put(
    String endpoint, {
    Map<String, dynamic>? body,
    Map<String, dynamic>? query,
    bool auth = false,
  }) async {
    final url = _buildUrl(endpoint, query);
    debugPrint('[Api] PUT $url body=$body');
    return http
        .put(
          url,
          headers: await _headers(auth: auth),
          body: jsonEncode(body ?? {}),
        )
        .timeout(_timeout);
  }

  static Future<http.Response> delete(
    String path, {
    bool auth = false,
  }) async {
    final headers = <String, String>{};

    if (auth) {
      final token = await TokenStorage.getToken();
      if (token != null) {
        headers['Authorization'] = 'Bearer $token';
      }
    }

    return http.delete(
      Uri.parse('${AppConstants.apiBaseUrl}$path'),
      headers: headers,
    );
  }

  /// ✅ ตัวนี้แหละที่แก้ error ทั้งหมด
  static Map<String, dynamic>? decodeBody(http.Response res) {
    try {
      final decoded = jsonDecode(res.body);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
      return null;
    } catch (_) {
      return null;
    }
  }
}
