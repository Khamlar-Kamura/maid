// ...existing code...
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:firebase_messaging/firebase_messaging.dart';
import 'user_preferences.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  static const String _backendBase = 'http://172.20.10.4:5001';

  static Future<void> initialize() async {
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings initializationSettingsIOS =
        DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const InitializationSettings initializationSettings =
        InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsIOS,
    );

    await _notificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        _handleNotificationTap(response);
      },
    );

    // FCM onMessage handler (foreground)
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print('FCM onMessage: ${message.notification?.title} - ${message.notification?.body}');
      showNotification(
        id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
        title: message.notification?.title ?? 'ແຈ້ງເຕືອນ',
        body: message.notification?.body ?? '',
        payload: message.data['payload']?.toString(),
      );
    });

    // Save token locally and register with backend if maidId known
    final token = await FirebaseMessaging.instance.getToken();
    if (token != null) {
      await UserPreferences.saveFcmToken(token);
      final maidId = await UserPreferences.getCurrentMaidId();
      if (maidId != null) {
        await _registerTokenWithServer(maidId, token);
      }
    }

    // Re-register when token refreshes
    FirebaseMessaging.instance.onTokenRefresh.listen((newToken) async {
      print('🔄 FCM token refreshed');
      await UserPreferences.saveFcmToken(newToken);
      final maidId = await UserPreferences.getCurrentMaidId();
      if (maidId != null) {
        await _registerTokenWithServer(maidId, newToken);
      }
    });
  }

  // Public: bind maid after login
  static Future<void> bindMaid(String maidId) async {
    final token = await FirebaseMessaging.instance.getToken();
    if (token == null) {
      print('⚠️ bindMaid: no FCM token yet');
      return;
    }
    await _registerTokenWithServer(maidId, token);
  }

  // Internal: POST token to backend
  static Future<void> _registerTokenWithServer(String maidId, String token) async {
    try {
      final uri = Uri.parse('$_backendBase/api/maids/$maidId/set-real-fcm-token');
      final resp = await http.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'fcm_token': token}),
      );

      if (resp.statusCode == 200 || resp.statusCode == 201) {
        print('✅ Registered FCM token with backend for maid $maidId');
        // Optionally mark registered in preferences if supported
        try {
          await UserPreferences.markFcmTokenRegistered();
        } catch (_) {}
      } else {
        print('❌ Failed to register FCM token: ${resp.statusCode} ${resp.body}');
      }
    } catch (e) {
      print('❌ Error registering FCM token: $e');
    }
  }

  // ...existing code...
  static Future<void> requestPermissions() async {
    await _notificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestExactAlarmsPermission();

    await _notificationsPlugin
        .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>()
        ?.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        );
  }

  static Future<void> showNotification({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {
    const AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
      'maid_hire_channel',
      'Maid Hire Notifications',
      channelDescription: 'Notifications for maid hire app',
      importance: Importance.max,
      priority: Priority.high,
      showWhen: false,
    );

    const DarwinNotificationDetails iOSPlatformChannelSpecifics =
        DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
      iOS: iOSPlatformChannelSpecifics,
    );

    await _notificationsPlugin.show(
      id,
      title,
      body,
      platformChannelSpecifics,
      payload: payload,
    );
  }

  static Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledTime,
    String? payload,
  }) async {
    const AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
      'maid_hire_channel',
      'Maid Hire Notifications',
      channelDescription: 'Scheduled notifications for maid hire app',
      importance: Importance.max,
      priority: Priority.high,
    );

    const DarwinNotificationDetails iOSPlatformChannelSpecifics =
        DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
      iOS: iOSPlatformChannelSpecifics,
    );

    await _notificationsPlugin.zonedSchedule(
  id,
  title,
  body,
  tz.TZDateTime.from(scheduledTime, tz.local),
  platformChannelSpecifics,
  androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
  uiLocalNotificationDateInterpretation:
      UILocalNotificationDateInterpretation.absoluteTime,
  payload: payload,
);
  }

  static Future<void> cancelNotification(int id) async {
    await _notificationsPlugin.cancel(id);
  }

  static Future<void> cancelAllNotifications() async {
    await _notificationsPlugin.cancelAll();
  }

  static void _handleNotificationTap(NotificationResponse response) {
    if (response.payload != null) {
      print('Notification tapped with payload: ${response.payload}');
      // navigation based on payload can be added here
    }
  }

  // ฟังก์ชันสำหรับแจ้งเตือนการชำระเงิน
  static Future<void> showPaymentNotification({
    required String customerName,
    required double amount,
    required String jobId,
    String? customerPhone,
  }) async {
    await showNotification(
      id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title: '💰 รับชำระเงินแล้ว!',
      body: 'คุณ$customerName ชำระเงิน ${amount.toStringAsFixed(0)} บาท\nงาน ID: $jobId',
      payload: 'payment:$jobId',
    );
  }

  // ฟังก์ชันสำหรับแจ้งเตือนงานใหม่
  static Future<void> showNewJobNotification({
    required String customerName,
    required String jobType,
    required String address,
    required String jobId,
  }) async {
    await showNotification(
      id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title: '🔔 ງານໃໝ່!',
      body: 'ທ່ານ$customerName ຈອງ$jobType\nທີ່ຢູ່: $address',
      payload: 'job:$jobId',
    );
  }

  // ฟังก์ชันสำหรับแจ้งเตือนการยกเลิกงาน
  static Future<void> showJobCancelledNotification({
    required String customerName,
    required String jobId,
    String? reason,
  }) async {
    await showNotification(
      id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title: '❌ ງານຖືກຍົກເລີກ',
      body: 'ທ່ານ$customerName ຍົກເລີກງານ ID: $jobId${reason != null ? '\nເຫດຜົນ: $reason' : ''}',
      payload: 'cancel:$jobId',
    );
  }

  // Specific notification methods for the maid hire app
  static Future<void> notifyJobAccepted(String jobTitle) async {
    await showNotification(
      id: 1,
      title: 'Job Accepted',
      body: 'Your job "$jobTitle" has been accepted by a maid!',
      payload: 'job_accepted',
    );
  }

  static Future<void> notifyJobCompleted(String jobTitle) async {
    await showNotification(
      id: 2,
      title: 'Job Completed',
      body: 'Job "$jobTitle" has been completed successfully!',
      payload: 'job_completed',
    );
  }

  static Future<void> notifyPaymentReceived(double amount) async {
    await showNotification(
      id: 3,
      title: 'Payment Received',
      body: 'You have received a payment of \$${amount.toStringAsFixed(2)}',
      payload: 'payment_received',
    );
  }

  static Future<void> scheduleJobReminder(String jobTitle, DateTime jobTime) async {
    final reminderTime = jobTime.subtract(Duration(hours: 1));
    if (reminderTime.isAfter(DateTime.now())) {
      await scheduleNotification(
        id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
        title: 'Job Reminder',
        body: 'You have a job "$jobTitle" starting in 1 hour',
         scheduledTime: reminderTime,
        payload: 'job_reminder',
      );
    }
  }
}
// ...existing code...