import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../services/api_service1.dart';

class OtpPage extends StatefulWidget {
  final String verificationId;
  final Map<String, dynamic> registerData;

  const OtpPage({
    super.key,
    required this.verificationId,
    required this.registerData,
  });

  @override
  State<OtpPage> createState() => _OtpPageState();
}

class _OtpPageState extends State<OtpPage> {
  final ApiService _api = ApiService();
  String otp = "";
  bool loading = false;
  void _show(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  // ...existing code...
  // ...existing code...
  Future<void> _verify() async {
    if (otp.length != 6) {
      _show("ກະລຸນາປ້ອນ OTP 6 ຕົວ");
      return;
    }
    setState(() => loading = true);

    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: widget.verificationId,
        smsCode: otp,
      );
      await FirebaseAuth.instance.signInWithCredential(credential);

      final user = FirebaseAuth.instance.currentUser;
      if (user == null) throw Exception("No Firebase user after sign-in");

      // บังคับ token ไม่เป็น null/ว่าง
      final idToken = await user.getIdToken() ?? "";
      if (idToken.isEmpty) throw Exception("Empty Firebase ID token");

      // Verify token (backend expects Bearer <token>)
      final ok = await _api.firebaseVerify(idToken);
      if (!ok) throw Exception("Backend verification failed");

      // Register user
      await _api.registerUser(widget.registerData);

      if (!mounted) return;
      setState(() => loading = false);
      _show("🎉 ລົງທະບຽນສຳເລັດ!");
      Navigator.popUntil(context, (route) => route.isFirst);
    } catch (e) {
      if (!mounted) return;
      setState(() => loading = false);
      _show("❌ ການຢືນຢັນລົ້ມເຫຼວ: $e");
    }
  }
// ...existing code...

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("ຢືນຢັນ OTP")),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            TextField(
              keyboardType: TextInputType.number,
              onChanged: (v) => otp = v,
              decoration: const InputDecoration(labelText: "ປ້ອນ OTP"),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: loading ? null : _verify,
              child: Text(loading ? "⏳ ກຳລັງກວດ OTP..." : "ຢືນຢັນ"),
            ),
          ],
        ),
      ),
    );
  }
}