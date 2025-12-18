import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../core/constants.dart';
import '../../../core/storage/token_storage.dart';

class MaidAuthService {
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
    final data = jsonDecode(res.body);
    if (res.statusCode == 200) {
      await TokenStorage.saveToken(data['token']);
      await TokenStorage.saveRole(data['role']?.toString() ?? 'maid');
      return {'success': true, 'token': data['token'], 'role': data['role']};
    }
    return {'success': false, 'message': data['message'] ?? 'Login failed'};
  }

  // ...existing code...
  Future<Map<String, dynamic>> registerStart({
    String? email,
    String? phone,
    String role = 'maid', // เพิ่ม role parameter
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
    return {'success': false, 'message': data['message'] ?? 'Register start failed'};
  }

  // ...existing code...
  Future<Map<String, dynamic>> registerConfirm({
    String? email,
    String? phone,
    String? password,
    String role = 'maid', // เพิ่ม role parameter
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
      // ถ้าแบ็กเอนด์ส่ง token/role กลับมาใน confirm ให้บันทึกไว้ด้วย
      final token = data['token']?.toString();
      final finalRole = (data['role'] ?? role).toString();
      if (token != null) await TokenStorage.saveToken(token);
      if (finalRole.isNotEmpty) await TokenStorage.saveRole(finalRole);

      return {
        'success': true,
        'account_id': data['account_id'],
        'role': finalRole,
        'token': token,
      };
    }
    return {'success': false, 'message': data['message'] ?? 'Register confirm failed'};
  }

  Future<Map<String, dynamic>> verifyOtp({required String firebaseIdToken}) async {
    final url = Uri.parse('${AppConstants.apiBaseUrl}${AppConstants.verifyOtp}');
    final res = await _client.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'idToken': firebaseIdToken}),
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
    return {'success': false, 'message': data['message'] ?? 'OTP verification failed'};
  }
}