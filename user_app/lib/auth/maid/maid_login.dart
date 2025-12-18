// ...existing code...
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart'; // เพิ่มสำหรับ kDebugMode / debugPrint
import '../../services/api_service2.dart';
import '../../services/user_preferences.dart';
import '../../services/notification_service.dart';

// ...existing code...

class MaidLoginPage extends StatefulWidget {
  const MaidLoginPage({super.key});

  @override
  State<MaidLoginPage> createState() => _MaidLoginPageState();
}

class _MaidLoginPageState extends State<MaidLoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _maidIdController = TextEditingController();
  final _fullNameController = TextEditingController();
  bool _isLoading = false;

  static const Color primary = Colors.teal;
  static const Color background = Colors.white;
  static const Color textColor = Color(0xFF000000);

  @override
  void dispose() {
    _maidIdController.dispose();
    _fullNameController.dispose();
    super.dispose();
  }

  String normalizeName(String name) =>
      name.trim().replaceAll(RegExp(r'\s+'), ' ');

  Future<void> _showErrorDialog(String message) async {
    if (!mounted) return;
    await showDialog(
      context: context,
      barrierDismissible: true,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: const [
            Icon(Icons.error_outline, color: primary),
            SizedBox(width: 8),
            Text('ແຈ້ງເຕືອນ', style: TextStyle(color: primary)),
          ],
        ),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('ປິດ', style: TextStyle(color: primary)),
          ),
        ],
      ),
    );
  }



  Future<void> _login() async {
    if (_isLoading) return;
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final maidId = _maidIdController.text.trim();
      final fullName = normalizeName(_fullNameController.text);

      final result = await ApiService.loginMaid(maidId, fullName);

      final maidProfile = await ApiService.getMaidProfile(maidId); // ✅ ไม่ต้องเช็ค null

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('token', result['token'] ?? '');

      await UserPreferences.saveMaidData(maidProfile);

      final perm = await FirebaseMessaging.instance.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
      debugPrint('🔔 FCM permission: ${perm.authorizationStatus}');

      final fcmToken = await FirebaseMessaging.instance.getToken();
      if (fcmToken != null) {
        await UserPreferences.saveFcmToken(fcmToken);
        await ApiService.registerFcmToken(maidId, fcmToken);
        await NotificationService.bindMaid(maidId);
        if (kDebugMode) debugPrint('✅ FCM token registered');
      } else {
        if (kDebugMode) debugPrint('⚠️ No FCM token');
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('ຍິນດີຕ້ອນຮັບ ${maidProfile.fullName}'),
          backgroundColor: primary,
        ),
      );

      if (!mounted) return;
      Navigator.of(context).pushReplacementNamed('/home/maid');
    } catch (e) {
      final raw = e.toString();
      final isAuthError = raw.contains('401') ||
          raw.contains('ข้อมูลรหัสแม่บ้านหรือชื่อไม่ถูกต้อง') ||
          raw.toLowerCase().contains('unauthorized') ||
          raw.toLowerCase().contains('not found');

      final message = isAuthError
          ? 'ຊື່ ຫຼື ລະຫັດບໍ່ຖືກຕ້ອງ'
          : 'ເກີດຂໍ້ຜິດພາດ: ${raw.replaceFirst('Exception: ', '')}';

      await _showErrorDialog(message);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
// ...existing code...

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: primary),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Stack(
        children: [
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: primary.withOpacity(0.08),
                      ),
                      padding: const EdgeInsets.all(24),
                      child: const Icon(Icons.cleaning_services,
                          size: 64, color: primary),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'ເຂົ້າລະບົບສຳລັບແມ່ບ້ານ',
                      style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: textColor),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'ກະລຸນາກອກລະຫັດແມ່ບ້ານ ແລະ ຊື່-ນາມສະກຸນ',
                      style: TextStyle(
                          fontSize: 16, color: Colors.teal.shade700),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 32),

                    // Maid ID
                    TextFormField(
                      controller: _maidIdController,
                      decoration: InputDecoration(
                        labelText: 'ລະຫັດແມ່ບ້ານ',
                        hintText: 'ຕົວຢ່າງ 730870',
                        prefixIcon: const Icon(Icons.badge, color: primary),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: const BorderSide(color: primary),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide:
                              BorderSide(color: primary.withOpacity(0.5)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide:
                              const BorderSide(color: primary, width: 2),
                        ),
                      ),
                      style: const TextStyle(color: textColor),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'ກະລຸນາກອກລະຫັດແມ່ບ້ານ';
                        }
                        if (value.length < 3) {
                          return 'ລະຫັດຕ້ອງຍາວຢ່າງນ້ອຍ 3 ຕົວອັກສອນ';
                        }
                        return null;
                      },
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: 16),

                    // Full name
                    TextFormField(
                      controller: _fullNameController,
                      decoration: InputDecoration(
                        labelText: 'ຊື່-ນາມສະກຸນ',
                        hintText: 'ກະລຸນາກອກຊື່ຂອງທ່ານ',
                        prefixIcon: const Icon(Icons.person, color: primary),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: const BorderSide(color: primary),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide:
                              BorderSide(color: primary.withOpacity(0.5)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide:
                              const BorderSide(color: primary, width: 2),
                        ),
                      ),
                      style: const TextStyle(color: textColor),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'ກະລຸນາກອກຊື່-ນາມສະກຸນ';
                        }
                        if (value.length < 2) {
                          return 'ຊື່ຕ້ອງຍາວຢ່າງນ້ອຍ 2 ຕົວອັກສອນ';
                        }
                        return null;
                      },
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) => _login(),
                    ),
                    const SizedBox(height: 28),

                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          elevation: 2,
                        ),
                        onPressed: _isLoading ? null : _login,
                        child: _isLoading
                            ? const SizedBox(
                                height: 22,
                                width: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.8,
                                  color: Colors.white,
                                ),
                              )
                            : const Text('ເຂົ້າລະບົບ',
                                style: TextStyle(fontSize: 18)),
                      ),
                    ),
                    const SizedBox(height: 20),

                    Text(
                      'ຖ້າບໍ່ມີລະຫັດແມ່ບ້ານ ກະລຸນາຕິດຕໍ່ຝ່າຍບຸກຄະລາກອນ',
                      style: TextStyle(
                          fontSize: 16, color: Colors.teal.shade700),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),

                    GestureDetector(
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                                'ຕິດຕໍ່: 02-xxx-xxxx ຫຼື support@maidhire.com'),
                            backgroundColor: primary,
                          ),
                        );
                      },
                      child: const Text(
                        'ຕິດຕໍ່ຝ່າຍສະໜັບສະໜູນ',
                        style: TextStyle(
                          fontSize: 16,
                          color: primary,
                          fontWeight: FontWeight.bold,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          if (_isLoading)
            IgnorePointer(
              child: Container(
                color: Colors.black.withOpacity(0.25),
              ),
            ),
        ],
      ),
    );
  }
}
// ...existing code...