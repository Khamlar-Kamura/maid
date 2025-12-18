import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../core/constants.dart';
import '../../../core/storage/token_storage.dart';

class MaidAuthController {
  final http.Client _client = http.Client();

  Future<Map<String, dynamic>> login({
    required String identifier,
    required String password,
  }) async {
    final url = Uri.parse('${AppConstants.apiBaseUrl}${AppConstants.login}');
    final res = await _client.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'identifier': identifier, 'password': password}),
    );

    final data = jsonDecode(res.body) as Map<String, dynamic>;
    if (res.statusCode == 200) {
      final token = data['token']?.toString();
      final role = data['role']?.toString();

      // บันทึก token/role ก่อนตรวจ
      if (token != null) await TokenStorage.saveToken(token);
      if (role != null) await TokenStorage.saveRole(role);

      // ยอมเฉพาะ maid เท่านั้น
      if (role != 'maid') {
        await TokenStorage.clearToken();
        await TokenStorage.clearRole();
        return {
          'success': false,
          'message': 'Forbidden: role=$role (maid required)',
        };
      }

      return {
        'success': true,
        'token': token,
        'role': role,
      };
    }

    return {
      'success': false,
      'message': data['message'] ?? 'Login failed',
    };
  }

  Future<Map<String, dynamic>> verifyOtp(String idToken) async {
    final url = Uri.parse('${AppConstants.apiBaseUrl}${AppConstants.verifyOtp}');
    final res = await _client.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'idToken': idToken}),
    );
    final data = jsonDecode(res.body);
    if (res.statusCode == 200) {
      return {
        'success': true,
        'phone': data['phone'],
        'email': data['email'],
        'firebase_uid': data['firebase_uid'],
      };
    }
    return {
      'success': false,
      'message': data['message'] ?? 'OTP verification failed',
    };
  }

  Future<Map<String, dynamic>> registerStart({
    String? email,
    String? phone,
    String role = 'maid',
  }) async {
    final url = Uri.parse('${AppConstants.apiBaseUrl}${AppConstants.registerStart}');
    final res = await _client.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'phone': phone, 'role': role}),
    );
    final data = jsonDecode(res.body);
    if (res.statusCode == 200) {
      return {'success': true, 'next': data['next']};
    }
    return {
      'success': false,
      'message': data['message'] ?? 'Register start failed',
    };
  }

  Future<Map<String, dynamic>> registerConfirm({
    String? email,
    String? phone,
    String? password,
    String role = 'maid',
    required String idToken,
  }) async {
    final url = Uri.parse('${AppConstants.apiBaseUrl}${AppConstants.registerConfirm}');
    final res = await _client.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email,
        'phone': phone,
        'password': password,
        'role': role,
        'idToken': idToken,
      }),
    );
    final data = jsonDecode(res.body);
    if (res.statusCode == 200) {
      return {'success': true, 'account_id': data['account_id']};
    }
    return {
      'success': false,
      'message': data['message'] ?? 'Register confirm failed',
    };
  }
}