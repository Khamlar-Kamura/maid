
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import '../../screens/main_screen.dart';
import 'user_register.dart';
import '../../services/api_service1.dart';


class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final ApiService api = ApiService();

  String emailOrName = "";
  String password = "";
  bool isLoading = false;
  bool _obscureText = true;

  // ==============================
  // INPUT STYLE
  // ==============================
  InputDecoration _dec(String label, IconData prefix, {Widget? suffix}) {
    const primary = Colors.teal;
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(prefix, color: primary),
      suffixIcon: suffix,
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: primary),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: primary.withOpacity(0.5)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: primary, width: 2),
      ),
    );
  }

  // ==============================
  // SHOW ERROR POPUP
  // ==============================
  Future<void> _showError(String msg) async {
    if (!mounted) return;
    const primary = Colors.teal;

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: const [
            Icon(Icons.info_outline, color: primary),
            SizedBox(width: 8),
            Text("ແຈ້ງເຕືອນ", style: TextStyle(color: primary, fontWeight: FontWeight.bold)),
          ],
        ),
        content: Text(msg),
        actions: [
          TextButton(
            style: TextButton.styleFrom(foregroundColor: primary),
            onPressed: () => Navigator.pop(context),
            child: const Text("ຕົກລົງ"),
          )
        ],
      ),
    );
  }

  // ==============================
  // LOGIN FUNCTION (ใช้ ApiService)
  // ==============================
  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => isLoading = true);

    try {
      // เรียก API แบบ user login
      final res = await api.login(
        isMaid: false,
        username: emailOrName,
        password: password,
      );

      // ============================
      // HANDLE SUCCESS
      // ============================
      final user = res["user"];
      final token = res["token"];

      if (user == null || token == null) {
        throw Exception("Server did not return user/token");
      }

      // Save token
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString("token", token);
      await prefs.setString("user_id", user["id"].toString());
      await prefs.setString("role", "user");

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("ຍິນດີຕ້ອນຮັບ ${user['name']}")),
      );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => MainScreen(userData: user, token: token)),
      );

    } catch (e) {
      await _showError("ຜິດພາດ: $e");
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  // ==============================
  // UI
  // ==============================
  @override
  Widget build(BuildContext context) {
    const Color primary = Colors.teal;
    const Color background = Colors.white;
    const Color text = Colors.black;

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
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
                      child: const Icon(Icons.cleaning_services, size: 64, color: primary),
                    ),
                    const SizedBox(height: 20),
                    const Text("ເຂົ້າສູ່ລະບົບ",
                        style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: text)),
                    const SizedBox(height: 32),

                    // Email / Name
                    TextFormField(
                      decoration: _dec("ອີເມວ ຫຼື ຊື່ຜູ້ໃຊ້", Icons.person),
                      onChanged: (v) => emailOrName = v,
                      validator: (v) => (v == null || v.isEmpty) ? "ກະລຸນາປ້ອນ" : null,
                    ),
                    const SizedBox(height: 16),

                    // Password
                    TextFormField(
                      decoration: _dec(
                        "ລະຫັດຜ່ານ",
                        Icons.lock,
                        suffix: IconButton(
                          icon: Icon(
                              _obscureText ? Icons.visibility_off : Icons.visibility,
                              color: primary),
                          onPressed: () => setState(() => _obscureText = !_obscureText),
                        ),
                      ),
                      obscureText: _obscureText,
                      onChanged: (v) => password = v,
                      validator: (v) => (v == null || v.isEmpty) ? "ກະລຸນາປ້ອນລະຫັດ" : null,
                    ),
                    const SizedBox(height: 28),

                    // Login Button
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
                        ),
                        onPressed: isLoading ? null : _login,
                        child: const Text("ເຂົ້າສູ່ລະບົບ", style: TextStyle(fontSize: 18)),
                      ),
                    ),

                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text("ຍັງບໍ່ທັນມີບັນຊີ? ", style: TextStyle(fontSize: 16)),
                        GestureDetector(
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const RegisterPage()),
                          ),
                          child: const Text(
                            "ສະໝັກສະມາຊິກ",
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.teal,
                              decoration: TextDecoration.underline,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

          if (isLoading)
            Container(
              color: Colors.black.withOpacity(0.3),
              child: const Center(
                child: SpinKitWaveSpinner(
                  color: Colors.teal,
                  size: 70,
                  waveColor: Color(0xFFB2DFDB),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
