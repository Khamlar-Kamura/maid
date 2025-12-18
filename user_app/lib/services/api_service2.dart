import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/earnings_model.dart';
import '../models/job_model.dart';
import '../models/maid_model.dart';

class ApiService {
  // ปรับตามเซิร์ฟเวอร์ของคุณ
  static const String baseUrl = 'http://172.20.10.2:5001';

  static const Map<String, String> _jsonHeaders = {
    'Content-Type': 'application/json',
  };

  // ----------------------------
  // Core HTTP helpers (ลดซ้ำซ้อน)
  // ----------------------------
  static Uri _buildUri(String path, {Map<String, dynamic>? query}) {
    final uri = Uri.parse('$baseUrl$path');
    if (query == null) return uri;
    return uri.replace(
      queryParameters: query.map((k, v) => MapEntry(k, v.toString())),
    );
  }

  static Future<http.Response> _request(
    String method,
    String path, {
    Map<String, dynamic>? query,
    Object? body,
    Map<String, String>? headers,
    Duration timeout = const Duration(seconds: 15),
  }) async {
    final uri = _buildUri(path, query: query);
    final h = {..._jsonHeaders, ...?headers};

    print('➡️ $method $uri');
    if (body != null) print('📦 Body: $body');

    late http.Response res;
    try {
      switch (method) {
        case 'GET':
          res = await http.get(uri, headers: h).timeout(timeout);
          break;
        case 'POST':
          res = await http.post(uri, headers: h, body: body).timeout(timeout);
          break;
        case 'PUT':
          res = await http.put(uri, headers: h, body: body).timeout(timeout);
          break;
        case 'PATCH':
          res = await http.patch(uri, headers: h, body: body).timeout(timeout);
          break;
        default:
          throw Exception('Unsupported method: $method');
      }

      print('⬅️ ${res.statusCode} ${res.body}');

      if (res.statusCode < 200 || res.statusCode >= 300) {
        if (res.statusCode == 404) {
          throw Exception('API endpoint not found: $path');
        }
        throw Exception(
            'Server error: ${res.statusCode} - ${res.body.isEmpty ? "<empty>" : res.body}');
      }
      return res;
    } catch (e) {
      print('❌ Request failed: $e');
      rethrow;
    }
  }

  static dynamic _decode(http.Response res) =>
      res.body.isEmpty ? null : jsonDecode(res.body);

  // ----------------------------
  // Auth / Maid
  // ----------------------------
  static Future<Map<String, dynamic>> loginMaid(
      String maidId, String fullName) async {
    final res = await _request(
      'POST',
      '/api/maids/login',
      body: jsonEncode({'maid_id': maidId, 'full_name': fullName}),
    );
    final data = _decode(res);
    return {
      'token': data['token'],
      'user': data['maid'] ?? data['user'],
    };
  }

  static Future<MaidModel> getMaidProfile(String maidId) async {
    final res = await _request('GET', '/api/maids/$maidId');
    return MaidModel.fromJson(_decode(res));
  }

  static Future<MaidModel> updateMaidProfile(MaidModel maid) async {
    final res = await _request(
      'PUT',
      '/api/maids/${maid.maidId}',
      body: jsonEncode(maid.toJson()),
    );
    return MaidModel.fromJson(_decode(res));
  }

  // ✅ แก้ไข FCM Token Registration
 // ...existing code...

  // ✅ แก้ไข FCM Token Registration
  static Future<Map<String, dynamic>> registerFcmToken(
      String maidId, String fcmToken) async {
    try {
      print('🔑 Registering FCM token for maid: $maidId');
      print('🔑 Token: ${fcmToken.substring(0, 20)}...');
      
      final res = await _request(
        'POST',
        '/api/maids/$maidId/fcm-token',
        body: jsonEncode({'fcm_token': fcmToken}),
      );
      
      final data = _decode(res);
      print('✅ FCM token registered successfully');
      print('📱 Notifications resent: ${data['notificationsResent'] ?? 0}');
      
      return data;
    } catch (e) {
      print('❌ FCM token registration failed: $e');
      rethrow;
    }
  }

  // ✅ Alias สำหรับโค้ดที่เรียกใช้ชื่อเก่า (แก้ error ใน login_screen.dart)
  static Future<Map<String, dynamic>> registerRealFcmToken(
      String maidId, String fcmToken) {
    return registerFcmToken(maidId, fcmToken);
  }

// ...existing code...

  // ✅ ดึงงานที่รอการตอบรับ (มี fallback route เผื่อ 404)
  static Future<List<JobModel>> getPendingNotifications(String maidId) async {
    try {
      final res = await _request(
        'GET', 
        '/api/maid-notifications/notifications/pending',
        query: {'maidId': maidId},
      );
      final data = _decode(res);
      if (data['success'] == true && data['jobs'] != null) {
        return (data['jobs'] as List)
            .map((e) => JobModel.fromNotification(e))
            .toList();
      }
      return [];
    } catch (e) {
      // ถ้า route แรกไม่อยู่ (404) ให้ลองเส้นทางใหม่ /api/notifications/pending
      if (!e.toString().contains('API endpoint not found')) {
        print('❌ Failed to get pending (primary): $e');
        return [];
      }
      try {
        final res2 = await _request(
          'GET',
          '/api/notifications/pending',
          query: {'maidId': maidId},
        );
        final data2 = _decode(res2);
        if (data2['success'] == true && data2['jobs'] != null) {
          return (data2['jobs'] as List)
              .map((e) => JobModel.fromNotification(e))
              .toList();
        }
        return [];
      } catch (e2) {
        print('❌ Failed to get pending (fallback): $e2');
        return [];
      }
    }
  }

// ...existing code...

  // ตอบรับ/ปฏิเสธงาน
  static Future<Map<String, dynamic>> respondToJob(
      String jobId, String maidId, String response) async {
    final res = await _request(
      'POST',
      '/api/maid-notifications/job/respond',
      body: jsonEncode({
        'jobId': jobId,
        'maidId': maidId,
        'response': response, // 'accept' or 'decline'
      }),
    );
    return _decode(res);
  }

  // ดึงงานที่รับแล้ว
  static Future<List<JobModel>> getAcceptedJobs(String maidId) async {
    try {
      final res = await _request(
        'GET', 
        '/api/maid-notifications/jobs/accepted/$maidId'
      );
      
      final data = _decode(res);
      if (data['success'] == true && data['jobs'] != null) {
        return (data['jobs'] as List)
            .map((e) => JobModel.fromAcceptedJob(e))
            .toList();
      }
      return [];
    } catch (e) {
      print('❌ Failed to get accepted jobs: $e');
      return [];
    }
  }

  // ----------------------------
  // Search / List
  // ----------------------------
  static Future<List<MaidModel>> searchMaids({
    String? location,
    List<String>? skills,
    double? minRating,
    MaidStatus? status,
  }) async {
    final query = <String, dynamic>{};
    if (location != null) query['location'] = location;
    if (skills != null && skills.isNotEmpty) {
      query['skills'] = skills.join(',');
    }
    if (minRating != null) query['min_rating'] = minRating;
    if (status != null) query['status'] = status.thai;

    final res = await _request('GET', '/api/maids', query: query);
    final data = _decode(res);
    if (data is List) {
      return data.map((e) => MaidModel.fromJson(e)).toList();
    } else if (data is Map && data.containsKey('maids')) {
      return (data['maids'] as List)
          .map((e) => MaidModel.fromJson(e))
          .toList();
    }
    throw Exception('Unexpected data format from /maids');
  }

  static Future<List<MaidModel>> getAllMaids() async {
    final res = await _request('GET', '/api/maids');
    final data = _decode(res);
    if (data is List) {
      return data.map((e) => MaidModel.fromJson(e)).toList();
    } else if (data is Map && data.containsKey('maids')) {
      return (data['maids'] as List)
          .map((e) => MaidModel.fromJson(e))
          .toList();
    }
    throw Exception('Unexpected data format from /maids');
  }

  static Future<MaidModel> getMaidById(String id) async {
    final res = await _request('GET', '/api/maids/$id');
    return MaidModel.fromJson(_decode(res));
  }

  // ----------------------------
  // Jobs (bookings) - เดิม
  // ----------------------------
  static Future<List<JobModel>> getJobsForMaid(String maidId) async {
    final res = await _request('GET', '/api/bookings/maid/$maidId');
    final data = _decode(res) as List<dynamic>;
    return data.map((e) => JobModel.fromJson(e)).toList();
  }

  static Future<JobModel> createJob(JobModel job) async {
    final res = await _request(
      'POST',
      '/api/bookings',
      body: jsonEncode(job.toJson()),
    );
    return JobModel.fromJson(_decode(res));
  }

  static Future<JobModel> updateJobStatus(
      String jobId, JobStatus status) async {
    final res = await _request(
      'PATCH',
      '/api/bookings/$jobId',
      body: jsonEncode({'status': status.toString().split('.').last}),
    );
    return JobModel.fromJson(_decode(res));
  }

  // ----------------------------
  // Earnings
  // ----------------------------
  static Future<List<EarningsModel>> getEarningsForMaid(
      String maidId) async {
    final res = await _request('GET', '/api/earnings/maid/$maidId');
    final data = _decode(res) as List<dynamic>;
    return data.map((e) => EarningsModel.fromJson(e)).toList();
  }

  static Future<EarningsSummary> getEarningsSummary(
      String maidId) async {
    final res = await _request('GET', '/api/earnings/summary/$maidId');
    return EarningsSummary.fromJson(_decode(res));
  }
}