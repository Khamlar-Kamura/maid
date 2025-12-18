import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/job_notification.dart';
import 'user_preferences.dart';

class JobService {
  static const String baseUrl = 'http://172.20.10.2:5001/api';

  // ດຶງວຽກທີ່ລໍຖ້າການຕອບຮັບ
  static Future<List<JobNotification>> getPendingJobs() async {
    try {
      final maid = await UserPreferences.getMaidData();
      if (maid == null) throw Exception('ບໍ່ພົບຂໍ້ມູນແມ່ບ້ານ');

      final url = Uri.parse('$baseUrl/notifications/pending?maidId=${maid.maidId}');
      final res = await http
          .get(url, headers: {'Content-Type': 'application/json'})
          .timeout(const Duration(seconds: 10));

      if (res.statusCode != 200) {
        throw Exception('ເຊີບເວີຜິດພາດ: ${res.statusCode}');
      }

      final data = jsonDecode(res.body);
      if (data['success'] != true) throw Exception('ບໍ່ສາມາດດຶງຂໍ້ມູນວຽກໄດ້');

      final list = (data['jobs'] as List? ?? []);
      return list.map((e) => JobNotification.fromJson(e)).toList();
    } catch (e) {
      throw Exception('ເກີດຂໍ້ຜິດພາດໃນການດຶງວຽກ: $e');
    }
  }

  // ຕອບຮັບ/ປະຕິເສດວຽກ
  static Future<bool> respondToJob(String jobId, String response) async {
    try {
      final maid = await UserPreferences.getMaidData();
      if (maid == null) throw Exception('ບໍ່ພົບຂໍ້ມູນແມ່ບ້ານ');
      if (jobId.isEmpty) throw Exception('jobId ວ່າງ - ສົ່ງ request ບໍ່ໄດ້');

      final url = Uri.parse('$baseUrl/job/respond');
      final body = jsonEncode({'jobId': jobId, 'maidId': maid.maidId, 'response': response});

      final res = await http
          .post(url, headers: {'Content-Type': 'application/json'}, body: body)
          .timeout(const Duration(seconds: 10));

      if (res.statusCode != 200) {
        final err = jsonDecode(res.body);
        throw Exception(err['error'] ?? 'ເຊີບເວີຜິດພາດ: ${res.statusCode}');
      }

      final data = jsonDecode(res.body);
      return data['success'] == true;
    } catch (e) {
      throw Exception('ເກີດຂໍ້ຜິດພາດໃນການຕອບວຽກ: $e');
    }
  }

  // ຮັບວຽກ
  static Future<bool> acceptJob(String jobId) => respondToJob(jobId, 'accept');

  // ປະຕິເສດວຽກ
  static Future<bool> declineJob(String jobId) => respondToJob(jobId, 'decline');
}