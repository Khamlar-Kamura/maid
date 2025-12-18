import 'dart:convert';

import 'package:maid_app/core/api/api_client.dart';
import 'package:maid_app/core/constants.dart';

class LocationService {
  /// =========================
  /// GET /locations/provinces
  /// =========================
  static Future<List<Map<String, dynamic>>> getProvinces() async {
    final res = await ApiClient.get(
      AppConstants.locationsProvinces,
      auth: false, // location เป็น public
    );

    if (res.statusCode != 200) {
      throw Exception('Failed to load provinces');
    }

    final data = jsonDecode(res.body);
    return List<Map<String, dynamic>>.from(
      data['provinces'] ?? [],
    );
  }

  /// =========================
  /// GET /locations/dristics?province_id=1
  /// =========================
  static Future<List<Map<String, dynamic>>> getDristics(
    int provinceId,
  ) async {
    final res = await ApiClient.get(
      '${AppConstants.locationsDristics}?province_id=$provinceId',
      auth: false,
    );

    if (res.statusCode != 200) {
      throw Exception('Failed to load dristics');
    }

    final data = jsonDecode(res.body);
    return List<Map<String, dynamic>>.from(
      data['dristics'] ?? [],
    );
  }

  /// =========================
  /// GET /locations/villages?dristic_id=101
  /// =========================
  static Future<List<Map<String, dynamic>>> getVillages(
    int dristicId,
  ) async {
    final res = await ApiClient.get(
      '${AppConstants.locationsVillages}?dristic_id=$dristicId',
      auth: false,
    );

    if (res.statusCode != 200) {
      throw Exception('Failed to load villages');
    }

    final data = jsonDecode(res.body);
    return List<Map<String, dynamic>>.from(
      data['villages'] ?? [],
    );
  }
}