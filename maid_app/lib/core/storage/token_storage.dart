import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class TokenStorage {
  // ใช้ secure storage (เข้ารหัส)
  static const _storage = FlutterSecureStorage();

  static const _tokenKey = 'auth_token';
  static const _roleKey = 'user_role';
  static const _accountIdKey = 'account_id';
  static const _fullNameKey = 'full_name';

  /// =========================
  /// SAVE
  /// =========================
  static Future<void> saveToken(String token) async {
    await _storage.write(key: _tokenKey, value: token);
  }

  static Future<void> saveRole(String role) async {
    await _storage.write(key: _roleKey, value: role);
  }

  static Future<void> saveAccountId(String accountId) async {
    await _storage.write(key: _accountIdKey, value: accountId);
  }

  static Future<void> saveFullName(String fullName) async {
    await _storage.write(key: _fullNameKey, value: fullName);
  }

  /// =========================
  /// READ
  /// =========================
  static Future<String?> getToken() async {
    return await _storage.read(key: _tokenKey);
  }

  static Future<String?> getRole() async {
    return await _storage.read(key: _roleKey);
  }

  static Future<String?> getAccountId() async {
    return await _storage.read(key: _accountIdKey);
  }

  static Future<String?> getFullName() async {
    return await _storage.read(key: _fullNameKey);
  }

  /// =========================
  /// DELETE
  /// =========================
  static Future<void> clearToken() async {
    await _storage.delete(key: _tokenKey);
  }

  static Future<void> clearRole() async {
    await _storage.delete(key: _roleKey);
  }

  static Future<void> clearAccountId() async {
    await _storage.delete(key: _accountIdKey);
  }

  static Future<void> clearFullName() async {
    await _storage.delete(key: _fullNameKey);
  }

  static Future<void> clearAll() async {
    await _storage.deleteAll();
  }
}