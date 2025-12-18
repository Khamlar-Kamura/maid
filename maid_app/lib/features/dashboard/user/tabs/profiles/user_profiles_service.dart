import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'package:maid_app/core/api/api_client.dart';
import 'package:maid_app/core/constants.dart';
import 'package:maid_app/core/storage/token_storage.dart';

class UserProfileService {
  // =========================
  // PROFILE
  // =========================

  /// GET /user/profile
  static Future<Map<String, dynamic>> getProfile() async {
    final res = await ApiClient.get(
      AppConstants.userProfile,
      auth: true,
    );

    if (res.statusCode != 200) {
      throw Exception('Failed to load profile');
    }

    return jsonDecode(res.body);
  }

  /// PUT /user/profile
  static Future<void> updateProfile(Map<String, dynamic> data) async {
    final res = await ApiClient.put(
      AppConstants.userProfile,
      body: data,
      auth: true,
    );

    if (res.statusCode != 200) {
      throw Exception('Update profile failed');
    }
  }

  // =========================
  // AVATAR
  // =========================

  /// POST /user/profile/avatar
  static Future<String> uploadAvatar(File imageFile) async {
    final token = await TokenStorage.getToken();
    if (token == null) throw Exception('No token');

    final uri = Uri.parse('${AppConstants.apiBaseUrl}/user/profile/avatar');

    final request = http.MultipartRequest('POST', uri);
    request.headers['Authorization'] = 'Bearer $token';

    request.files.add(
      await http.MultipartFile.fromPath('file', imageFile.path),
    );

    final response = await http.Response.fromStream(await request.send());

    if (response.statusCode != 200) {
      throw Exception('Upload avatar failed');
    }

    return jsonDecode(response.body)['avatar_url'];
  }

  // =========================
  // ADDRESSES
  // =========================

  /// GET /user/addresses
  static Future<Map<String, dynamic>> getAddresses() async {
    final res = await ApiClient.get(
      AppConstants.userAddresses,
      auth: true,
    );

    debugPrint('GET ADDRESSES => ${res.body}');

    if (res.statusCode != 200) {
      throw Exception('Failed to load addresses');
    }

    return jsonDecode(res.body);
  }

  /// POST /user/addresses
  static Future<Map<String, dynamic>> createAddress(
    Map<String, dynamic> data,
  ) async {
    final res = await ApiClient.post(
      AppConstants.userAddresses,
      body: data,
      auth: true,
    );

    if (res.statusCode == 200 || res.statusCode == 201) {
      return jsonDecode(res.body);
    }

    throw Exception('Create address failed');
  }

  /// PUT /user/addresses/:id
  static Future<void> updateAddress(
    String addressId,
    Map<String, dynamic> data,
  ) async {
    final res = await ApiClient.put(
      '${AppConstants.userAddresses}/$addressId',
      body: data,
      auth: true,
    );

    if (res.statusCode != 200) {
      throw Exception('Update address failed');
    }
  }

  /// DELETE /user/addresses/:id
  static Future<void> deleteAddress(String addressId) async {
    final res = await ApiClient.delete(
      '${AppConstants.userAddresses}/$addressId',
      auth: true,
    );

    if (res.statusCode != 200) {
      throw Exception('Delete address failed');
    }
  }

  // =========================
  // ADDRESS IMAGES
  // =========================

  /// POST /user/addresses/:id/images
  static Future<Map<String, dynamic>> uploadAddressImage(
    String addressId,
    File imageFile,
  ) async {
    final token = await TokenStorage.getToken();
    if (token == null) throw Exception('No token');

    final uri = Uri.parse(
      '${AppConstants.apiBaseUrl}/user/addresses/$addressId/images',
    );

    final request = http.MultipartRequest('POST', uri);
    request.headers['Authorization'] = 'Bearer $token';

    request.files.add(
      await http.MultipartFile.fromPath('file', imageFile.path),
    );

    final response = await http.Response.fromStream(await request.send());

    if (response.statusCode != 201) {
      throw Exception('Upload address image failed');
    }

    return jsonDecode(response.body);
  }

  /// DELETE /user/address-images/:imageId
  static Future<void> deleteAddressImage(String imageId) async {
    final res = await ApiClient.delete(
      '${AppConstants.userAddressImages}/$imageId',
      auth: true,
    );

    if (res.statusCode != 200) {
      throw Exception('Delete address image failed');
    }
  }
}
