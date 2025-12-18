import '../../../core/api/api_client.dart';
import '../../../core/constants.dart';

class UserAuthService {
  /// =========================
  /// LOGIN
  /// =========================
  static Future<Map<String, dynamic>> login({
    required String identifier,
    required String password,
  }) async {
    final res = await ApiClient.post(
      AppConstants.login,
      body: {
        'identifier': identifier,
        'password': password,
      },
    );

    if (res.statusCode != 200) {
      throw Exception('Login failed');
    }

    return ApiClient.decodeBody(res)!;
  }

  /// =========================
  /// REGISTER START (ตรวจซ้ำ + ส่ง OTP)
  /// ❌ ไม่ต้องส่ง full_name
  /// =========================
  static Future<Map<String, dynamic>> registerStart({
    String? email,
    String? phone,
  }) async {
    final res = await ApiClient.post(
      AppConstants.registerStart,
      body: {
        'email': email,
        'phone': phone,
        'role': 'user',
      },
    );

    if (res.statusCode != 200) {
      throw Exception('Register start failed');
    }

    return ApiClient.decodeBody(res)!;
  }

  /// =========================
  /// REGISTER CONFIRM (สร้างบัญชีจริง)
  /// ✅ ต้องส่ง full_name
  /// =========================
  static Future<Map<String, dynamic>> registerConfirm({
    required String fullName, // ✅ เพิ่ม
    String? email,
    String? phone,
    String? password,
    required String idToken,
  }) async {
    final res = await ApiClient.post(
      AppConstants.registerConfirm,
      body: {
        'full_name': fullName, // ✅ ส่งไป backend
        'email': email,
        'phone': phone,
        'password': password,
        'role': 'user',
        'idToken': idToken,
      },
    );

    if (res.statusCode != 200) {
      throw Exception('Register confirm failed');
    }

    return ApiClient.decodeBody(res)!;
  }
}