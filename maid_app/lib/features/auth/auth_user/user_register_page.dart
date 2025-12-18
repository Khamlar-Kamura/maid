import 'dart:convert';
import 'package:flutter/material.dart';


import 'user_login_page.dart';
import '../../auth_shared/otp_page.dart';
import '../../../core/constants.dart';
import '../../../core/api/api_client.dart';

class UserRegisterPage extends StatefulWidget {
  const UserRegisterPage({super.key});

  @override
  State<UserRegisterPage> createState() => _UserRegisterPageState();
}

class _UserRegisterPageState extends State<UserRegisterPage> {
  final _formKey = GlobalKey<FormState>();

  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController(text: '+85620');
  final _passwordController = TextEditingController();

  bool _loading = false;

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _showSnack(String msg, {Color? color}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: color),
    );
  }

  String? _normalizeLaosPhone(String? phone) {
    if (phone == null) return null;
    var p = phone.trim().replaceAll(' ', '');
    if (p.isEmpty) return null;

    if (p.startsWith('+856')) {
      if (!p.startsWith('+85620')) {
        p = '+85620${p.substring(4)}';
      }
    } else if (p.startsWith('20')) {
      p = '+856$p';
    } else if (p.startsWith('0')) {
      final rest = p.substring(1);
      p = rest.startsWith('20') ? '+856$rest' : '+85620$rest';
    } else {
      p = '+85620$p';
    }
    return p;
  }

  Future<void> _register() async {
    if (_loading) return;
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);

    try {
      final phone = _normalizeLaosPhone(_phoneController.text);

      /// =====================
      /// STEP 1: register-start
      /// =====================
      final startRes = await ApiClient.post(
        AppConstants.registerStart,
        body: {
          'email': _emailController.text.trim().isEmpty
              ? null
              : _emailController.text.trim(),
          'phone': phone,
          'role': 'user',
        },
      );

      if (startRes.statusCode != 200) {
        final msg =
            jsonDecode(startRes.body)['message'] ?? 'เริ่มสมัครไม่สำเร็จ';
        _showSnack(msg, color: Colors.red);
        return;
      }

      /// =====================
      /// STEP 2: OTP
      /// =====================
      final idToken = await Navigator.push<String>(
        context,
        MaterialPageRoute(
          builder: (_) => OtpPage(phone: phone!),
        ),
      );

      if (idToken == null) {
        _showSnack('กรุณายืนยัน OTP', color: Colors.red);
        return;
      }

      /// =====================
      /// STEP 3: register-confirm
      /// =====================
      final confirmRes = await ApiClient.post(
        AppConstants.registerConfirm,
        body: {
          'full_name': _fullNameController.text.trim(),
          'email': _emailController.text.trim().isEmpty
              ? null
              : _emailController.text.trim(),
          'phone': phone,
          'password': _passwordController.text,
          'role': 'user',
          'idToken': idToken,
        },
      );

      if (confirmRes.statusCode == 200) {
        _showSnack('สมัครสมาชิกสำเร็จ', color: Colors.teal);

        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const UserLoginPage()),
        );
      } else {
        final msg =
            jsonDecode(confirmRes.body)['message'] ?? 'สมัครไม่สำเร็จ';
        _showSnack(msg, color: Colors.red);
      }
    } catch (e) {
      _showSnack('เกิดข้อผิดพลาด: $e', color: Colors.red);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final teal = Colors.teal;

    return Scaffold(
      appBar: AppBar(
        title: const Text('สมัครสมาชิก'),
        backgroundColor: Colors.white,
        foregroundColor: teal,
        elevation: 0,
      ),
      body: Center(
        child: SingleChildScrollView(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      Icon(Icons.person_add, size: 42, color: teal),
                      const SizedBox(height: 16),
                      const Text(
                        'สร้างบัญชีผู้ใช้',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 20),

                      /// FULL NAME
                      TextFormField(
                        controller: _fullNameController,
                        decoration: const InputDecoration(
                          labelText: 'ชื่อ-นามสกุล *',
                          prefixIcon: Icon(Icons.person_outline),
                        ),
                        validator: (v) =>
                            v == null || v.trim().isEmpty
                                ? 'กรุณากรอกชื่อ'
                                : null,
                      ),
                      const SizedBox(height: 12),

                      /// EMAIL
                      TextFormField(
                        controller: _emailController,
                        decoration: const InputDecoration(
                          labelText: 'อีเมล (ไม่บังคับ)',
                          prefixIcon: Icon(Icons.email_outlined),
                        ),
                      ),
                      const SizedBox(height: 12),

                      /// PHONE
                      TextFormField(
                        controller: _phoneController,
                        decoration: const InputDecoration(
                          labelText: 'เบอร์โทร *',
                          prefixIcon: Icon(Icons.phone_outlined),
                        ),
                        keyboardType: TextInputType.phone,
                        validator: (v) =>
                            v == null || v.trim().isEmpty
                                ? 'กรุณากรอกเบอร์โทร'
                                : null,
                      ),
                      const SizedBox(height: 12),

                      /// PASSWORD
                      TextFormField(
                        controller: _passwordController,
                        obscureText: true,
                        decoration: const InputDecoration(
                          labelText: 'รหัสผ่าน *',
                          prefixIcon: Icon(Icons.lock_outline),
                        ),
                        validator: (v) =>
                            v != null && v.length >= 6
                                ? null
                                : 'อย่างน้อย 6 ตัวอักษร',
                      ),

                      const SizedBox(height: 24),

                      /// SUBMIT
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: _loading ? null : _register,
                          style: FilledButton.styleFrom(
                            backgroundColor: teal,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          child: _loading
                              ? const CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                )
                              : const Text('สมัครสมาชิก'),
                        ),
                      ),

                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const UserLoginPage()),
                          );
                        },
                        child: const Text('มีบัญชีแล้ว? เข้าสู่ระบบ'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}