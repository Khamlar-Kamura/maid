import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/booking_model.dart';

class ApiService {
  final String baseUrl = "http://172.20.10.2:5001/api";
  final String appBase = "http://172.20.10.2:5001";

  static const Map<String, String> reverseStatusMapping = {
    'pending': 'ລໍຖ້າດຳເນີນການ',
    'confirmed': 'ຍືນຢັນແລ້ວ',
    'in_progress': 'ກຳລັງດຳເນີນການ',
    'completed': 'ສຳເລັດແລ້ວ',
    'cancelled': 'ຍົກເລີກແລ້ວ',
  };

  Map<String, String> _getHeaders(String token) {
    return {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
    };
  }

  void _logRequest(String method, String url, [Map<String, dynamic>? body]) {
    print("=== API REQUEST ===");
    print("METHOD: $method");
    print("URL: $url");
    if (body != null) print("BODY: ${jsonEncode(body)}");
  }

  void _logResponse(http.Response response) {
    print("=== API RESPONSE ===");
    print("STATUS: ${response.statusCode}");
    print("BODY: ${response.body}");
  }

  Exception _handleApiError(http.Response response, String operation) {
    try {
      final errorData = json.decode(response.body);
      return Exception('$operation failed: ${errorData['message'] ?? response.body}');
    } catch (_) {
      return Exception('$operation failed: HTTP ${response.statusCode}');
    }
  }

  List<Map<String, dynamic>> _convertStatusInResponseList(List<dynamic> dataList) {
    return dataList.map((item) {
      if (item is Map<String, dynamic> && item.containsKey('status')) {
        final eng = item['status'];
        item['status'] = reverseStatusMapping[eng] ?? eng;
      }
      return item as Map<String, dynamic>;
    }).toList();
  }

  // ===========================================================
  // Auth routes mapped to your Fastify backend
  // ===========================================================
  // POST /auth/register  -> authController.registerUser
  Future<Map<String, dynamic>> registerUser(Map<String, dynamic> registerData) async {
    final url = Uri.parse('$appBase/auth/register');
    _logRequest("POST", url.toString(), registerData);

    final res = await http.post(url, headers: {"Content-Type": "application/json"}, body: jsonEncode(registerData));
    _logResponse(res);

    if (res.statusCode == 200 || res.statusCode == 201) {
      return jsonDecode(res.body);
    } else {
      throw Exception("Register failed: ${res.body}");
    }
  }

  // POST /auth/login  -> authController.loginUser
  Future<Map<String, dynamic>> loginUser({required String identifier, required String password}) async {
    final url = Uri.parse('$appBase/auth/login');
    final body = {"identifier": identifier, "password": password};
    _logRequest("POST", url.toString(), body);

    final res = await http.post(url, headers: {"Content-Type": "application/json"}, body: jsonEncode(body));
    _logResponse(res);

    if (res.statusCode == 200) {
      return jsonDecode(res.body);
    } else {
      throw Exception("Login failed: ${res.body}");
    }
  }

  // POST /auth/firebase-verify  -> authController.firebaseVerifyOTP
  Future<bool> firebaseVerify(String idToken) async {
    final url = Uri.parse('$appBase/auth/firebase-verify');
    _logRequest("POST", url.toString(), {"firebaseToken": idToken});

    final res = await http.post(
      url,
      headers: {
        "Authorization": "Bearer $idToken",
        "Content-Type": "application/json",
      },
    );
    _logResponse(res);

    if (res.statusCode == 200) {
      return true;
    } else {
      throw Exception("OTP Verification failed: ${res.body}");
    }
  }

  // Optional: OTP send and register-with-otp (if you still use non-Firebase OTP)
  Future<http.Response> sendOtp({required String phone}) {
    final url = Uri.parse('$appBase/auth/send-otp');
    final body = {"phone": phone};
    _logRequest("POST", url.toString(), body);
    return http.post(url, headers: {"Content-Type": "application/json"}, body: jsonEncode(body)).timeout(const Duration(seconds: 10));
  }

  Future<http.Response> registerWithOtpFromMap({required Map<String, dynamic> registerData, required String otp}) {
    final url = Uri.parse('$appBase/auth/register-with-otp');
    final payload = {...registerData, 'otp': otp};
    _logRequest("POST", url.toString(), payload);
    return http.post(url, headers: {"Content-Type": "application/json"}, body: jsonEncode(payload)).timeout(const Duration(seconds: 15));
  }

  // ===========================================================
  // Maid + User unified login (keep if needed)
  // ===========================================================
  Future<Map<String, dynamic>> login({
    required bool isMaid,
    String? username,
    String? password,
    String? maidId,
    String? fullName,
  }) async {
    late final String url;
    late final Map<String, dynamic> body;

    if (isMaid) {
      url = "$baseUrl/maids/login";
      body = {"maid_id": maidId, "full_name": fullName};
    } else {
      url = "$appBase/auth/login";
      final isEmail = username!.contains("@");
      body = isEmail ? {"email": username, "password": password} : {"name": username, "password": password};
    }

    _logRequest("POST", url, body);
    final res = await http.post(Uri.parse(url), headers: {"Content-Type": "application/json"}, body: jsonEncode(body));
    _logResponse(res);

    if (res.statusCode == 200) {
      return jsonDecode(res.body);
    } else {
      final resp = jsonDecode(res.body);
      throw Exception(resp["message"] ?? "Login failed");
    }
  }

  // ===========================================================
  // Bookings
  // ===========================================================
  Future<List<Booking>> fetchMyBookings(String token) async {
    final url = '$baseUrl/bookings/my-bookings';
    _logRequest('GET', url);

    final response = await http.get(Uri.parse(url), headers: _getHeaders(token));
    _logResponse(response);

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      final converted = _convertStatusInResponseList(data);
      return converted.map((json) => Booking.fromJson(json)).toList();
    } else if (response.statusCode == 404) {
      return [];
    } else {
      throw _handleApiError(response, 'Fetch bookings');
    }
  }
}