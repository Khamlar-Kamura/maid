import 'dart:convert';

import 'package:flutter/material.dart';
import '../../../core/api/api_client.dart';

import '../../../core/constants.dart';
import '../../../core/storage/token_storage.dart';



class UserLoginPage extends StatefulWidget {
  const UserLoginPage({super.key});

  @override
  State<UserLoginPage> createState() => _UserLoginPageState();
}

class _UserLoginPageState extends State<UserLoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _identifierController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscure = true;
  bool _loading = false;

  @override
  void dispose() {
    _identifierController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final res = await ApiClient.post(
        AppConstants.login,
        body: {
          'identifier': _identifierController.text.trim(),
          'password': _passwordController.text,
        },
      );

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        final token = data['token']?.toString();
        final role = data['role']?.toString();

        if (token != null) await TokenStorage.saveToken(token);
        if (role != null) await TokenStorage.saveRole(role);

        if (!mounted) return;

        // อนุญาตเฉพาะ role 'user'
        if (role != 'user') {
          await TokenStorage.clearToken();
          await TokenStorage.clearRole();
          _showError('ບັນຊີນີ້ບໍ່ແມ່ນຜູ້ໃຊ້ (role=$role)');
          return;
        }

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('ເຂົ້າລະບົບຜູ້ໃຊ້ສຳເລັດ')),
        );

        // ไปหน้าแดชบอร์ดผู้ใช้ และแทนที่หน้าปัจจุบัน
        Navigator.of(context).pushReplacementNamed('/user/dashboard');
      } else {
        final message = _extractErrorMessage(res.body);
        _showError(message ?? 'ການເຂົ້າລະບົບບໍ່ສຳເລັດ (${res.statusCode})');
      }
    } catch (e) {
      _showError('ເກີດຂໍ້ຜິດພາດ: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String? _extractErrorMessage(String body) {
    try {
      final obj = jsonDecode(body);
      if (obj is Map<String, dynamic>) {
        return obj['message']?.toString() ?? obj['error']?.toString();
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: Colors.redAccent),
    );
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
        title: const Text('ເຂົ້າສູ່ລະບົບຜູ້ໃຊ້'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Card(
            elevation: 2,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.lock_outline, color: teal, size: 42),
                    const SizedBox(height: 16),
                    Text(
                      'ເຂົ້າສູ່ລະບົບຜູ້ໃຊ້',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: Colors.black87,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    const SizedBox(height: 20),
                    TextFormField(
                      controller: _identifierController,
                      textInputAction: TextInputAction.next,
                      keyboardType: TextInputType.text,
                      decoration: InputDecoration(
                        labelText: 'ຊື່ ຫຼື ເບີໂທ',
                        prefixIcon: const Icon(Icons.person_outline),
                        focusedBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: teal, width: 1.5),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty) ? 'ກະລຸນາໃສ່ຊື່ ຫຼື ເບີໂທ' : null,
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
                        focusedBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: teal, width: 1.5),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      validator: (v) => (v == null || v.isEmpty) ? 'ກະລຸນາໃສ່ລະຫັດຜ່ານ' : null,
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: teal,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: _loading ? null : _login,
                        child: _loading
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                              )
                            : const Text('ເຂົ້າສູ່ລະບົບ', style: TextStyle(color: Colors.white)),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: _loading
                          ? null
                          : () => Navigator.of(context).pushNamed('/user/register'),
                      style: TextButton.styleFrom(foregroundColor: teal),
                      child: const Text('ຍັງບໍ່ມີບັນຊີ? ສະໝັກຜູ້ໃຊ້'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}