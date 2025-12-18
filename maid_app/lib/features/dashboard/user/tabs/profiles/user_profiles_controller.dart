import 'package:flutter/foundation.dart';
import 'user_profiles_service.dart';
import 'package:maid_app/core/storage/token_storage.dart';
import 'dart:io';

class UserProfilesController extends ChangeNotifier {
  /// =========================
  /// STATE
  /// =========================
  bool _loading = false;
  String? _error;

  Map<String, dynamic>? _profile;
  List<Map<String, dynamic>> _addresses = [];

  bool get loading => _loading;
  String? get error => _error;

  Map<String, dynamic>? get profile => _profile;
  List<Map<String, dynamic>> get addresses => _addresses;

  /// =========================
  /// HELPERS
  /// =========================
  void _setLoading(bool value) {
    _loading = value;
    notifyListeners();
  }

  void _setError(String? message) {
    _error = message;
    notifyListeners();
  }

  /// =========================
  /// LOAD PROFILE ONLY
  /// =========================
  Future<void> loadProfile() async {
    try {
      _setLoading(true);
      _setError(null);

      final data = await UserProfileService.getProfile();

      debugPrint('PROFILE RAW => $data');

      _profile = data['profile'];
    } catch (e) {
      debugPrint('LOAD PROFILE ERROR => $e');
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  /// =========================
  /// LOAD ADDRESSES ONLY ✅
  /// =========================
  Future<void> loadAddresses() async {
    try {
      _setLoading(true);
      _setError(null);

      final data = await UserProfileService.getAddresses();

      debugPrint('ADDRESSES RAW => $data');

      _addresses = List<Map<String, dynamic>>.from(
        data['addresses'] ?? [],
      );

      debugPrint('ADDRESSES COUNT => ${_addresses.length}');
    } catch (e) {
      debugPrint('LOAD ADDRESSES ERROR => $e');
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  /// =========================
  /// UPDATE PROFILE
  /// =========================
  Future<bool> updateProfile({
    required String fullName,
    String? avatarUrl,
    String? dateOfBirth,
  }) async {
    try {
      _setLoading(true);
      _setError(null);

      await UserProfileService.updateProfile({
        'full_name': fullName,
        'avatar_url': avatarUrl,
        'date_of_birth': dateOfBirth,
      });

      await loadProfile();
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// =========================
  /// ADDRESS CRUD
  /// =========================
  Future<bool> addAddress(Map<String, dynamic> data) async {
    try {
      _setLoading(true);
      _setError(null);

      await UserProfileService.createAddress(data);
      await loadAddresses();
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> updateAddress(
    String addressId,
    Map<String, dynamic> data,
  ) async {
    try {
      _setLoading(true);
      _setError(null);

      await UserProfileService.updateAddress(addressId, data);
      await loadAddresses();
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> deleteAddress(String addressId) async {
    try {
      _setLoading(true);
      _setError(null);

      await UserProfileService.deleteAddress(addressId);
      await loadAddresses();
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// =========================
  /// ADDRESS IMAGES
  /// =========================
  Future<bool> addAddressImage(
  String addressId,
  File imageFile,
) async {
  try {
    _setLoading(true);
    _setError(null);

    await UserProfileService.uploadAddressImage(
      addressId,
      imageFile,
    );

    await loadAddresses();
    return true;
  } catch (e) {
    _setError(e.toString());
    return false;
  } finally {
    _setLoading(false);
  }
}

  Future<bool> deleteAddressImage(String imageId) async {
    try {
      _setLoading(true);
      _setError(null);

      await UserProfileService.deleteAddressImage(imageId);
      await loadAddresses();
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// =========================
  /// LOGOUT
  /// =========================
  Future<void> logout() async {
    _setLoading(true);
    _setError(null);

    try {
      await TokenStorage.clearAll();
      clear();
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  /// =========================
  /// CLEAR
  /// =========================
  void clear() {
    _profile = null;
    _addresses = [];
    _error = null;
    _loading = false;
    notifyListeners();
  }
}