import 'package:flutter/material.dart';
import '../../../core/storage/token_storage.dart';
import 'maid_auth_service.dart';

class MaidLoginPage extends StatefulWidget {
  const MaidLoginPage({super.key});

  @override
  State<MaidLoginPage> createState() => _MaidLoginPageState();
}

class _MaidLoginPageState extends State<MaidLoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _identifierController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _loading = false;
  bool _obscure = true;
  final _service = MaidAuthService();

  @override
  void dispose() {
    _identifierController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _showSnack(String msg, {Color? color}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: color),
    );
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    final res = await _service.login(
      identifier: _identifierController.text.trim(),
      password: _passwordController.text,
    );
    if (!mounted) return;
    setState(() => _loading = false);

    if (res['success'] == true) {
      final role = res['role']?.toString();
      if (role != 'maid') {
        await TokenStorage.clearToken();
        await TokenStorage.clearRole();
        _showSnack('ບັນຊີນີ້ບໍ່ແມ່ນແມ່ບ້ານ (role=$role)', color: Colors.redAccent);
        return;
      }
      _showSnack('ເຂົ້າລະບົບແມ່ບ້ານສຳເລັດ', color: Colors.teal);
      // ไปหน้าแดชบอร์ดแม่บ้าน และแทนที่หน้าปัจจุบัน
      Navigator.of(context).pushReplacementNamed('/maid/dashboard');
    } else {
      _showSnack(res['message']?.toString() ?? 'ເຂົ້າລະບົບບໍ່ສຳເລັດ', color: Colors.redAccent);
    }
  }

  @override
  Widget build(BuildContext context) {
    final teal = Colors.teal;
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('ເຂົ້າລະບົບແມ່ບ້ານ'),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 8),
                  Column(
                    children: const [
                      Icon(Icons.cleaning_services_outlined, color: Colors.teal, size: 64),
                      SizedBox(height: 12),
                      Text(
                        'ເຂົ້າລະບົບແມ່ບ້ານ',
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: Colors.black87),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  TextFormField(
                    controller: _identifierController,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'ອີເມວ ຫຼື ເບີໂທ',
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'ກະລຸນາໃສ່ອີເມວ/ເບີໂທ' : null,
                  ),
                  const SizedBox(height: 12),

                  TextFormField(
                    controller: _passwordController,
                    obscureText: _obscure,
                    decoration: InputDecoration(
                      labelText: 'ລະຫັດຜ່ານ',
                      prefixIcon: const Icon(Icons.lock_outline),
                      suffixIcon: IconButton(
                        icon: Icon(_obscure ? Icons.visibility : Icons.visibility_off),
                        onPressed: () => setState(() => _obscure = !_obscure),
                      ),
                    ),
                    validator: (v) => (v == null || v.isEmpty) ? 'ກະລຸນາໃສ່ລະຫັດຜ່ານ' : null,
                  ),
                  const SizedBox(height: 22),

                  SizedBox(
                    height: 48,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: teal,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: _loading ? null : _login,
                      child: _loading
                          ? const SizedBox(
                              height: 22,
                              width: 22,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                            )
                          : const Text('ເຂົ້າລະບົບ'),
                    ),
                  ),
                  const SizedBox(height: 12),

                  TextButton(
                    onPressed: _loading
                        ? null
                        : () => Navigator.of(context).pushNamed('/maid/register'),
                    child: const Text('ຍັງບໍ່ມີບັນຊີ? ລົງທະບຽນແມ່ບ້ານ'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}