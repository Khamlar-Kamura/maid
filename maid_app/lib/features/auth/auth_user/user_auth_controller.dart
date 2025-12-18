import 'package:flutter/foundation.dart';
import '../../../core/storage/token_storage.dart';
import 'user_auth_service.dart';

class UserAuthController extends ChangeNotifier {
  bool loading = false;
  String? error;

  /// =========================
  /// LOGIN
  /// =========================
  Future<bool> login({
    required String identifier,
    required String password,
  }) async {
    try {
      loading = true;
      error = null;
      notifyListeners();

      final data = await UserAuthService.login(
        identifier: identifier,
        password: password,
      );

      final token = data['token']?.toString();
      final role = data['role']?.toString();
      final accountId = data['account_id']?.toString();
      final fullName = data['full_name']?.toString(); // ✅ เพิ่ม

      if (token == null || role == null || accountId == null) {
        throw Exception('Invalid login response');
      }

      if (role != 'user') {
        throw Exception('Forbidden: role=$role');
      }

      // ✅ save auth data
      await TokenStorage.saveToken(token);
      await TokenStorage.saveRole(role);
      await TokenStorage.saveAccountId(accountId);

      // (ถ้าคุณมี method นี้ แนะนำให้เก็บ)
      if (fullName != null && fullName.isNotEmpty) {
        await TokenStorage.saveFullName(fullName);
      }

      return true;
    } catch (e) {
      error = _friendlyError(e);
      await TokenStorage.clearAll();
      notifyListeners();
      return false;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  /// =========================
  /// LOGOUT
  /// =========================
  Future<void> logout() async {
    await TokenStorage.clearAll();
  }

  /// =========================
  /// ERROR FORMATTER
  /// =========================
  String _friendlyError(Object e) {
    final msg = e.toString();
    if (msg.contains('Forbidden')) return 'ບັນຊີນີ້ບໍ່ແມ່ນຜູ້ໃຊ້';
    if (msg.contains('Invalid login')) return 'ຂໍ້ມູນລັອກອິນຜິດພາດ';
    return 'ລັອກອິນບໍ່ສຳເລັດ';
  }
}