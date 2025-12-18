import 'package:flutter/material.dart';
import '../../auth_shared/otp_page.dart';
import 'maid_auth_service.dart';

class MaidRegisterPage extends StatefulWidget {
  const MaidRegisterPage({super.key});

  @override
  State<MaidRegisterPage> createState() => _MaidRegisterPageState();
}

class _MaidRegisterPageState extends State<MaidRegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController(text: '+85620');
  final _passwordController = TextEditingController();
  bool _loading = false;
  final _service = MaidAuthService();

  @override
  void dispose() {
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
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final email = _emailController.text.trim().isEmpty
          ? null
          : _emailController.text.trim();
      final phone = _normalizeLaosPhone(_phoneController.text);

      // Step 1: register-start
      final start = await _service.registerStart(email: email, phone: phone);
      if (start['success'] != true) {
        _showSnack(start['message']?.toString() ?? 'ສະໝັກບໍ່ສຳເລັດ',
            color: Colors.redAccent);
        return;
      }

      // Step 2: go to OTP page and await idToken
      String? idToken;
      if (mounted && phone != null && phone.isNotEmpty) {
        idToken = await Navigator.of(context).push<String>(
          MaterialPageRoute(builder: (_) => OtpPage(phone: phone)),
        );
      }
      if (idToken == null) {
        _showSnack('ຕ້ອງຢືນຢັນ OTP ເພື່ອສະໝັກ',
            color: Colors.redAccent);
        return;
      }

      // Step 3: register-confirm
      final confirm = await _service.registerConfirm(
        email: email,
        phone: phone,
        password:
            _passwordController.text.isEmpty ? null : _passwordController.text,
        idToken: idToken,
      );
      if (confirm['success'] == true) {
        _showSnack('ສະໝັກແມ່ນສຳເລັດ', color: Colors.teal);
        if (mounted) Navigator.of(context).maybePop();
      } else {
        _showSnack(confirm['message']?.toString() ?? 'ສະໝັກບໍ່ສຳເລັດ',
            color: Colors.redAccent);
      }
    } catch (e) {
      _showSnack('เกิดข้อผิดพลาด: $e', color: Colors.redAccent);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final teal = Colors.teal;
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: teal,
        title: const Text('สมัครสมาชิกแม่บ้าน'),
      ),
      body: Center(
        child: SingleChildScrollView(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.cleaning_services_outlined,
                          color: teal, size: 42),
                      const SizedBox(height: 16),
                      Text(
                        'สร้างบัญชีแม่บ้าน',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              color: Colors.black87,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                      const SizedBox(height: 20),
                      TextFormField(
                        controller: _emailController,
                        decoration: InputDecoration(
                          labelText: 'อีเมล (ตัวเลือก)',
                          prefixIcon: const Icon(Icons.email_outlined),
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12)),
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: teal, width: 1.5),
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        decoration: InputDecoration(
                          labelText: 'เบอร์โทร (เริ่มต้น +85620...)',
                          prefixIcon: const Icon(Icons.phone_outlined),
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12)),
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: teal, width: 1.5),
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _passwordController,
                        obscureText: true,
                        decoration: InputDecoration(
                          labelText: 'รหัสผ่าน',
                          prefixIcon: const Icon(Icons.lock_outline),
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12)),
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: teal, width: 1.5),
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        validator: (v) => (v == null || v.length < 6)
                            ? 'รหัสผ่านอย่างน้อย 6 ตัวอักษร'
                            : null,
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: FilledButton(
                              style: FilledButton.styleFrom(
                                  backgroundColor: teal,
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 14),
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12))),
                              onPressed: _loading ? null : _register,
                              child: _loading
                                  ? const SizedBox(
                                      height: 20,
                                      width: 20,
                                      child: CircularProgressIndicator(
                                          strokeWidth: 2, color: Colors.white))
                                  : const Text('สมัครสมาชิก',
                                      style: TextStyle(color: Colors.white)),
                            ),
                          ),
                        ],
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
