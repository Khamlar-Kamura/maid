import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/maid_model.dart';

class UserPreferences {
  static const String _keyMaidData = 'maid_data';
  static const String _keyIsLoggedIn = 'is_logged_in';
  static const String _keyMaidId = 'maid_id';
  static const String _keyFcmToken = 'fcm_token';
  static const String _keyFcmTokenRegistered = 'fcm_token_registered';
  static const String _keyLastFcmSync = 'last_fcm_sync';

  // Save maid login data
  static Future<void> saveMaidData(MaidModel maid) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyMaidData, jsonEncode(maid.toJson()));
    await prefs.setBool(_keyIsLoggedIn, true);
    await prefs.setString(_keyMaidId, maid.maidId);
  }

  // Get maid data
  static Future<MaidModel?> getMaidData() async {
    final prefs = await SharedPreferences.getInstance();
    final maidDataString = prefs.getString(_keyMaidData);
    
    if (maidDataString != null) {
      try {
        final maidJson = jsonDecode(maidDataString);
        return MaidModel.fromJson(maidJson);
      } catch (e) {
        // If there's an error parsing the data, clear it
        await clearUserData();
        return null;
      }
    }
    return null;
  }

  // Check if user is logged in
  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyIsLoggedIn) ?? false;
  }

  // Get current maid ID
  static Future<String?> getCurrentMaidId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyMaidId);
  }

  // Clear all user data (logout)
  static Future<void> clearUserData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyMaidData);
    await prefs.remove(_keyIsLoggedIn);
    await prefs.remove(_keyMaidId);
    await prefs.remove(_keyFcmToken);
    await prefs.remove(_keyFcmTokenRegistered);
    await prefs.remove(_keyLastFcmSync);
  }

  // Update maid data
  static Future<void> updateMaidData(MaidModel maid) async {
    await saveMaidData(maid);
  }

  // ✅ Enhanced FCM Token Management
  
  // Save FCM token with registration status
  static Future<void> saveFcmToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyFcmToken, token);
    print('💾 FCM token saved: ${token.substring(0, 20)}...');
  }

  // Get FCM token
  static Future<String?> getFcmToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyFcmToken);
  }

  // Mark FCM token as registered with server
  static Future<void> markFcmTokenRegistered() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyFcmTokenRegistered, true);
    await prefs.setString(_keyLastFcmSync, DateTime.now().toIso8601String());
    print('✅ FCM token marked as registered');
  }

  // Check if FCM token is registered
  static Future<bool> isFcmTokenRegistered() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyFcmTokenRegistered) ?? false;
  }

  // Get last FCM sync time
  static Future<DateTime?> getLastFcmSync() async {
    final prefs = await SharedPreferences.getInstance();
    final syncString = prefs.getString(_keyLastFcmSync);
    if (syncString != null) {
      try {
        return DateTime.parse(syncString);
      } catch (e) {
        return null;
      }
    }
    return null;
  }

  // Force FCM re-registration
  static Future<void> forceFcmReregistration() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyFcmTokenRegistered, false);
    await prefs.remove(_keyLastFcmSync);
    print('🔄 FCM re-registration forced');
  }

  // Check if needs FCM token update (every 24 hours or when not registered)
  static Future<bool> needsFcmTokenUpdate() async {
    final isRegistered = await isFcmTokenRegistered();
    if (!isRegistered) return true;
    
    final lastSync = await getLastFcmSync();
    if (lastSync == null) return true;
    
    final hoursSinceSync = DateTime.now().difference(lastSync).inHours;
    return hoursSinceSync >= 24;
  }

  // Clear FCM token (optional, for logout)
  static Future<void> clearFcmToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyFcmToken);
    await prefs.remove(_keyFcmTokenRegistered);
    await prefs.remove(_keyLastFcmSync);
    print('🗑️ FCM token cleared');
  }

  // ✅ Debug Methods
  
  // Debug print current state
  static Future<void> debugPrintState() async {
    final maid = await getMaidData();
    final fcmToken = await getFcmToken();
    final isRegistered = await isFcmTokenRegistered();
    final lastSync = await getLastFcmSync();
    
    print('🔍 UserPreferences Debug:');
    print('   Maid: ${maid?.fullName} (ID: ${maid?.maidId})');
    print('   FCM Token: ${fcmToken != null ? '${fcmToken.substring(0, 20)}...' : 'NULL'}');
    print('   FCM Registered: $isRegistered');
    print('   Last Sync: $lastSync');
    print('   Needs Update: ${await needsFcmTokenUpdate()}');
  }
}