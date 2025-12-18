import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'dart:io';

class PaymentScreen extends StatefulWidget {
  final Map<String, dynamic> booking;
  const PaymentScreen({super.key, required this.booking});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  bool isSubmitting = false;
  String? currentFcmToken; // เก็บ FCM token

  @override
  void initState() {
    super.initState();
    _initializeFCM(); // Initialize FCM ตั้งแต่เริ่มต้น
  }

  Future<String?> getToken() async =>
      (await SharedPreferences.getInstance()).getString('token');
  Future<String?> getUserId() async =>
      (await SharedPreferences.getInstance()).getString('user_id');
  
  // ✅ ปรับปรุง FCM Token initialization
  Future<void> _initializeFCM() async {
    try {
      print('🔄 Initializing FCM...');
      
      // Request permission first
      NotificationSettings settings = await FirebaseMessaging.instance.requestPermission(
        alert: true,
        badge: true,
        sound: true,
        carPlay: false,
        criticalAlert: false,
        provisional: false,
      );

      if (settings.authorizationStatus == AuthorizationStatus.authorized) {
        print('✅ FCM permission granted');
        
        // Get FCM token
        String? token = await FirebaseMessaging.instance.getToken();
        
        if (token != null) {
          print('✅ FCM Token obtained: ${token.substring(0, 30)}...');
          setState(() {
            currentFcmToken = token;
          });
          
          // บันทึกลง SharedPreferences
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('fcm_token', token);
          
          // Update FCM token with server ทันที
          await _updateFcmTokenOnServer(token);
        } else {
          print('❌ Failed to get FCM token');
        }
      } else {
        print('❌ FCM permission denied: ${settings.authorizationStatus}');
      }
    } catch (e) {
      print('❌ FCM initialization error: $e');
    }
  }

  // ✅ เพิ่มฟังก์ชันอัปเดต FCM token กับ server
  Future<void> _updateFcmTokenOnServer(String fcmToken) async {
    try {
      final token = await getToken();
      final userId = await getUserId();
      
      if (token == null || userId == null) {
        print('⚠️ Cannot update FCM token: missing auth token or user ID');
        return;
      }

      print('📡 Updating FCM token on server...');
      print('🔑 FCM Token: ${fcmToken.substring(0, 30)}...');
      
      final response = await http.post(
        Uri.parse('http://172.20.10.2:5001/api/users/$userId/fcm-token'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'fcm_token': fcmToken}),
      );

      if (response.statusCode == 200) {
        print('✅ FCM token updated on server successfully');
      } else {
        print('⚠️ Failed to update FCM token on server: ${response.statusCode}');
        print('Response: ${response.body}');
      }
    } catch (e) {
      print('❌ Error updating FCM token on server: $e');
    }
  }

  Future<String?> getFcmToken() async {
    // ใช้ token ที่ได้จาก initialization
    if (currentFcmToken != null) {
      return currentFcmToken;
    }

    try {
      // ถ้ายังไม่มี ให้ลองดึงใหม่
      String? token = await FirebaseMessaging.instance.getToken();
      if (token != null) {
        print('📱 FCM Token obtained (fallback): ${token.substring(0, 20)}...');
        setState(() {
          currentFcmToken = token;
        });
        
        // บันทึกลง SharedPreferences
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('fcm_token', token);
        
        // อัปเดต server
        await _updateFcmTokenOnServer(token);
      }
      return token;
    } catch (e) {
      print('❌ FCM Token error: $e');
      return null;
    }
  }

  // แสดง Loading Dialog
  void _showLoadingDialog(BuildContext context, String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return WillPopScope(
          onWillPop: () async => false,
          child: AlertDialog(
            content: Container(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SpinKitWave(
                    color: Colors.teal,
                    size: 50.0,
                  ),
                  const SizedBox(height: 20),
                  Text(
                    message,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'ກະລຸນາລໍຖ້າ...',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _hideLoadingDialog(BuildContext context) {
    if (Navigator.canPop(context)) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _submitBooking(BuildContext context) async {
    if (isSubmitting) return;
    
    setState(() => isSubmitting = true);
    
    _showLoadingDialog(context, 'ກຳລັງດຳເນີນການຊຳລະເງິນ...');

    try {
      final token = await getToken();
      final userId = await getUserId();
      final fcmToken = await getFcmToken();

      print('=== Pre-submission Check ===');
      print('Auth Token: ${token?.substring(0, 20) ?? 'null'}...');
      print('User ID: $userId');
      print('FCM Token: ${fcmToken?.substring(0, 30) ?? 'null'}...');

      if (token == null) {
        _hideLoadingDialog(context);
        setState(() => isSubmitting = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('ກະລຸນາລ໋ອກອິນກ່ອນ'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      if (userId == null) {
        _hideLoadingDialog(context);
        setState(() => isSubmitting = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('ບໍ່ພົບຂໍ້ມູນຜູ້ໃຊ້'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      // ⚠️ แจ้งเตือนถ้าไม่มี FCM token
      if (fcmToken == null) {
        print('⚠️ Warning: No FCM token available');
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('⚠️ ไม่สามารถรับการแจ้งเตือนได้ แต่จะดำเนินการต่อ'),
            backgroundColor: Colors.orange,
            duration: Duration(seconds: 3),
          ),
        );
      }

      final bookingId = const Uuid().v4();
      final bookingDate = DateTime.now();
      final expiresAt = widget.booking['expires_at'] ??
          DateTime.now().add(const Duration(hours: 2)).toIso8601String();

      String getValidTime(dynamic time) {
        if (time is DateTime) {
          return "${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}:00";
        }
        if (time is String && RegExp(r'^\d{2}:\d{2}(:\d{2})?$').hasMatch(time)) {
          return time.length == 5 ? "$time:00" : time;
        }
        return "09:00:00";
      }

      String getValidDate(dynamic date) {
        if (date is DateTime) {
          return date.toIso8601String().split('T')[0];
        }
        if (date is String && RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(date)) {
          return date;
        }
        return DateTime.now().toIso8601String().split('T')[0];
      }

      final bookingPayload = {
        'booking_id': bookingId,
        'service_type': widget.booking['service_type'] ?? widget.booking['service'],
        'user_id': userId,
        'residence': widget.booking['residence'],
        'bedrooms': widget.booking['bedrooms'] ?? 1,
        'bathrooms': widget.booking['bathrooms'] ?? 1,
        'other_rooms': widget.booking['other_rooms'] ?? widget.booking['otherRooms'] ?? [],
        'special_services': widget.booking['special_services'] ?? widget.booking['specialServices'] ?? [],
        'hours': widget.booking['hours'] ?? 2.0,
        'date': getValidDate(widget.booking['date']),
        'time': getValidTime(widget.booking['time']),
        'address': widget.booking['address'],
        'total_price': widget.booking['total_price'] ?? widget.booking['price'],
        'status': 'ລໍຖ້າດຳເນີນການ',
        'booking_date': bookingDate.toIso8601String(),
        'expires_at': expiresAt,
        'fcm_token': fcmToken, // ✅ ส่ง FCM token
        'platform': Platform.isIOS ? 'ios' : 'android',
        'payment_status': 'pending',
        'payment_method': 'cash',
        // ✅ เพิ่มข้อมูล debug
        'has_fcm_token': fcmToken != null,
        'fcm_token_length': fcmToken?.length ?? 0,
      };

      print('=== Submitting Booking ===');
      print('Payload keys: ${bookingPayload.keys.toList()}');
      print('Service: ${bookingPayload['service_type']}');
      print('User ID: ${bookingPayload['user_id']}');
      print('Date: ${bookingPayload['date']}');
      print('Time: ${bookingPayload['time']}');
      print('FCM Token present: ${fcmToken != null}');
      print('FCM Token length: ${fcmToken?.length ?? 0}');
      if (fcmToken != null) {
        print('FCM Token preview: ${fcmToken.substring(0, 30)}...');
      }

      final response = await http.post(
        Uri.parse('http://172.20.10.2:5001/api/bookings'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(bookingPayload),
      );
      
      print('=== API Response ===');
      print('Status: ${response.statusCode}');
      print('Headers: ${response.headers}');
      print('Body: ${response.body}');

      _hideLoadingDialog(context);

      if (response.statusCode == 200 || response.statusCode == 201) {
        print('✅ Booking created successfully');
        
        final responseData = jsonDecode(response.body);
        print('Response data: $responseData');
        
        if (mounted) {
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (BuildContext context) {
              return AlertDialog(
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.check_circle,
                      color: Colors.green,
                      size: 60,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'ການຈອງສຳເລັດ! 🎉',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      fcmToken != null 
                        ? 'ແມ່ບ້ານຈະໄດ້ຮັບການແຈ້ງເຕືອນທັນທີ 🔔'
                        : 'ການຈອງສຳເລັດ แຕ່ອາດບໍ່ໄດ້ຮັບການແຈ້ງເຕືອນ ⚠️',
                      style: TextStyle(
                        fontSize: 14,
                        color: fcmToken != null ? Colors.green : Colors.orange,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    if (responseData['booking'] != null && responseData['booking']['booking_id'] != null)
                      Text(
                        'ລະຫັດການຈອງ: ${responseData['booking']['booking_id']}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                          fontFamily: 'monospace',
                        ),
                        textAlign: TextAlign.center,
                      ),
                  ],
                ),
                actions: [
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () {
                      Navigator.of(context).pop();
                      Navigator.of(context).pop(true);
                    },
                    child: const Text('ຕົກລົງ'),
                  ),
                ],
              );
            },
          );
        }
      } else {
        print('❌ Booking creation failed');
        dynamic errorData;
        try {
          errorData = json.decode(response.body);
        } catch (e) {
          errorData = {'message': response.body};
        }
        
        if (mounted) {
          showDialog(
            context: context,
            builder: (BuildContext context) {
              return AlertDialog(
                title: const Row(
                  children: [
                    Icon(Icons.error, color: Colors.red),
                    SizedBox(width: 8),
                    Text('ເກີດຂໍ້ຜິດພາດ'),
                  ],
                ),
                content: Text(
                  'ບັນທຶກການຈອງບໍ່ສຳເລັດ:\n${errorData['message'] ?? errorData.toString()}',
                  style: const TextStyle(fontSize: 14),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('ຕົກລົງ'),
                  ),
                ],
              );
            },
          );
        }
      }
    } catch (e) {
      print('❌ Network error: $e');
      _hideLoadingDialog(context);
      
      if (mounted) {
        showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              title: const Row(
                children: [
                  Icon(Icons.wifi_off, color: Colors.orange),
                  SizedBox(width: 8),
                  Text('ຜິດພາດເຄືອຂ່າຍ'),
                ],
              ),
              content: Text('ກະລຸນາກວດສອບການເຊື່ອມຕໍ່ອິນເຕີເນັດ:\n$e'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('ຕົກລົງ'),
                ),
              ],
            );
          },
        );
      }
    } finally {
      if (mounted) setState(() => isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ສະຫຼຸບການຈອງ', style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.teal,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      backgroundColor: Colors.grey[50],
      body: Center(
        child: SingleChildScrollView(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  // ✅ แสดง FCM Status
                  Card(
                    elevation: 2,
                    color: currentFcmToken != null 
                      ? Colors.green.withOpacity(0.05)
                      : Colors.orange.withOpacity(0.05),
                    shape: RoundedRectangleBorder(
                      side: BorderSide(
                        color: currentFcmToken != null ? Colors.green : Colors.orange, 
                        width: 1
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Column(
                        children: [
                          Icon(
                            currentFcmToken != null 
                              ? Icons.notifications_active
                              : Icons.notifications_off,
                            color: currentFcmToken != null ? Colors.green : Colors.orange,
                            size: 30,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            currentFcmToken != null 
                              ? '🔔 ລະບົບແຈ້ງເຕືອນພ້ອມແລ້ວ'
                              : '⚠️ ລະບົບແຈ້ງເຕືອນບໍ່ພ້ອມ',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: currentFcmToken != null ? Colors.green[700] : Colors.orange[700],
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            currentFcmToken != null 
                              ? 'ເມື່ອຊຳລະເງິນສຳເລັດ ແມ່ບ້ານຈະໄດ້ຮັບການແຈ້ງເຕືອນທັນທີ'
                              : 'ອາດບໍ່ໄດ້ຮັບການແຈ້ງເຕືອນ ແຕ່ສາມາດດຳເນີນການຕໍ່ໄດ້',
                            style: TextStyle(
                              color: currentFcmToken != null ? Colors.green[600] : Colors.orange[600],
                              fontSize: 12,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Card(
                    elevation: 0,
                    color: Colors.teal.withOpacity(0.05),
                    shape: RoundedRectangleBorder(
                      side: const BorderSide(color: Colors.teal, width: 1.5),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Table(
                        columnWidths: const {
                          0: FlexColumnWidth(2),
                          1: FlexColumnWidth(3),
                        },
                        children: [
                          _row('ບໍລິການ:', widget.booking['service_type'] ?? widget.booking['service'] ?? '-'),
                          _row('ປະເພດທີ່ພັກ:', widget.booking['residence'] ?? '-'),
                          _row('ຈຳນວນຫ້ອງນອນ:', widget.booking['bedrooms']?.toString() ?? '1'),
                          _row('ຈຳນວນຫ້ອງນ້ຳ:', widget.booking['bathrooms']?.toString() ?? '1'),
                          _row('ຫ້ອງອື່ນໆ:', _formatOtherRooms(widget.booking)),
                          _row('ວັນທີ:', widget.booking['date'] ?? '-'),
                          _row('ເວລາ:', widget.booking['time'] ?? '-'),
                          _row('ທີ່ຢູ່:', _formatAddress(widget.booking['address'])),
                          _row('ບໍລິການພິເສດ:', _formatSpecialServices(widget.booking)),
                          _row('ຊົ່ວໂມງ:', widget.booking['hours']?.toString() ?? '2'),
                          _row('ລາຄາລວມ:', '${(widget.booking['total_price'] ?? widget.booking['price'] ?? 0).toStringAsFixed(0)} ກີບ'),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24)
            .copyWith(bottom: MediaQuery.of(context).padding.bottom + 16),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.3),
              spreadRadius: 2,
              blurRadius: 5,
            ),
          ],
        ),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: isSubmitting ? Colors.grey : Colors.teal,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          onPressed: isSubmitting ? null : () => _submitBooking(context),
          child: isSubmitting
              ? const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    ),
                    SizedBox(width: 12),
                    Text(
                      'ກຳລັງດຳເນີນການ...',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ],
                )
              : const Text(
                  'ຢືນຢັນການຊຳລະເງິນ 🔔',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
        ),
      ),
    );
  }
}

// Helper functions remain the same...
TableRow _row(String label, String value) {
  return TableRow(
    children: [
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 8.0),
        child: Text(label,
            style: const TextStyle(
                fontWeight: FontWeight.bold, color: Colors.black54)),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 8.0),
        child: Text(value, style: const TextStyle(fontWeight: FontWeight.w500)),
      ),
    ],
  );
}

String _formatOtherRooms(Map<String, dynamic> booking) {
  final otherRooms = booking['other_rooms'] ?? booking['otherRooms'];
  if (otherRooms is List && otherRooms.isNotEmpty) {
    return otherRooms.join(', ');
  }
  return 'ບໍ່ມີ';
}

String _formatSpecialServices(Map<String, dynamic> booking) {
  final specialServices = booking['special_services'] ?? booking['specialServices'];
  if (specialServices is List && specialServices.isNotEmpty) {
    return specialServices.join(', ');
  }
  return 'ບໍ່ມີ';
}

String _formatAddress(dynamic address) {
  if (address == null) return '-';
  if (address is String) return address;
  if (address is Map) {
    final location = address['location'];
    final lat = location is Map ? location['latitude'] : address['lat'];
    final lng = location is Map ? location['longitude'] : address['lng'];
    final parts = [
      if (address['name'] != null) 'ຊື່: ${address['name']}',
      if (address['placeName'] != null) 'ຊື່ສະຖານທີ່: ${address['placeName']}',
      if (address['phone'] != null) 'ເບີ: ${address['phone']}',
      if (address['details'] != null && address['details'].toString().isNotEmpty)
        'ລາຍລະອຽດ: ${address['details']}',
      if (address['note'] != null && address['note'].toString().isNotEmpty)
        'ໝາຍເຫດ: ${address['note']}',
      if (lat != null && lng != null) 'ພິກັດ: $lat, $lng',
    ];
    return parts.isNotEmpty ? parts.join('\n') : '-';
  }
  return address.toString();
}