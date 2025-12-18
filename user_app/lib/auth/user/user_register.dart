import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../services/api_service1.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();

  String name = "", email = "", password = "", phone = "";
  String village = "", city = "", province = "";
  int age = 0;

  bool isLoading = false;
  String? _profileImageBase64;

  static const primary = Colors.teal;
  final _api = ApiService();

  Future<void> _pickImage() async {
    final img = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 40);
    if (img == null) return;
    final bytes = await img.readAsBytes();
    setState(() => _profileImageBase64 = base64Encode(bytes));
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _sendOtp() async {
    print("\n================ DEBUG OTP START =================");

    // 1️⃣ Validate form
    if (!_formKey.currentState!.validate()) {
      print("[DEBUG][FORM] ❌ Invalid form data");
      _showMessage("ฟอร์มไม่ถูกต้อง");
      return;
    }

    // 2️⃣ Validate phone format
    final rawPhone = phone.trim();
    print("[DEBUG][PHONE] raw = $rawPhone");

    final isDigits = RegExp(r'^\d+$').hasMatch(rawPhone);
    print("[DEBUG][PHONE] numeric = $isDigits");

    if (!isDigits || !rawPhone.startsWith("20") || rawPhone.length < 8) {
      print("[DEBUG][PHONE] ❌ INVALID phone format");
      _showMessage("ເບີໂທບໍ່ຖືກຕ້ອງ (ຕ້ອງເລີ່ມ 20...)");
      return;
    }

    final fullPhone = "+856$rawPhone";
    print("[DEBUG][PHONE] final = $fullPhone");

    // 3️⃣ Check Firebase initialized
    try {
      final app = FirebaseAuth.instance.app;
      print("[DEBUG][FIREBASE] name = ${app.name}");
      print("[DEBUG][FIREBASE] projectId = ${app.options.projectId}");
      print("[DEBUG][FIREBASE] apiKey = ${app.options.apiKey}");
      print("[DEBUG][FIREBASE] appId = ${app.options.appId}");
    } catch (e) {
      print("[DEBUG][FIREBASE] ❌ Firebase NOT initialized: $e");
    }

    // 4️⃣ Start OTP
    setState(() => isLoading = true);
    print("[DEBUG][OTP] Calling verifyPhoneNumber() ...");

    try {
      await FirebaseAuth.instance.verifyPhoneNumber(
        phoneNumber: fullPhone,
        timeout: const Duration(seconds: 60),

        verificationCompleted: (credential) async {
          print("⚡ [CALLBACK] verificationCompleted()");
          print("[DEBUG][credential] $credential");

          try {
            await FirebaseAuth.instance.signInWithCredential(credential);
            final token = await FirebaseAuth.instance.currentUser?.getIdToken();
            print("[DEBUG][AUTO LOGIN TOKEN] ${token?.substring(0, 12)}...");

          } catch (e, st) {
            print("[DEBUG][ERROR] auto verification failed: $e\n$st");
          }
        },

        verificationFailed: (e) async {
          print("❌ [CALLBACK] verificationFailed()");
          print("[DEBUG][error.code] = ${e.code}");
          print("[DEBUG][error.message] = ${e.message}");

          if (!mounted) return;
          setState(() => isLoading = false);
          _showMessage(e.message ?? "Firebase Error");
        },

        codeSent: (verificationId, resendToken) async {
          print("📩 [CALLBACK] codeSent()");
          print("[DEBUG][verificationId] = $verificationId");
          print("[DEBUG][resendToken] = $resendToken");

          if (!mounted) return;
          setState(() => isLoading = false);

          Navigator.pushNamed(context, "/otp", arguments: {
            "verificationId": verificationId,
            "registerData": {
              "role": "user",
              "name": name,
              "email": email,
              "password": password,
              "phone": rawPhone,
              "full_phone": fullPhone,
              "age": age,
              "village": village,
              "city": city,
              "province": province,
              "profile_image": _profileImageBase64,
            }
          });
        },

        codeAutoRetrievalTimeout: (verificationId) {
          print("⌛ [CALLBACK] AUTO TIMEOUT");
          print("[DEBUG][verificationId] = $verificationId");
          if (!mounted) return;
          setState(() => isLoading = false);
        },
      );
    } catch (e, st) {
      print("🔥 [EXCEPTION] verifyPhoneNumber() crashed");
      print("[DEBUG][error] $e");
      print("[DEBUG][stacktrace] $st");

      if (!mounted) return;
      setState(() => isLoading = false);
      _showMessage("ส่ง OTP ล้มเหลว: $e");
    }

    print("================ DEBUG OTP END =================\n");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("ສະໝັກສະມາຊິກ"), backgroundColor: primary),
      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: ListView(
                children: [
                  GestureDetector(
                    onTap: _pickImage,
                    child: CircleAvatar(
                      radius: 50,
                      backgroundColor: Colors.grey[300],
                      backgroundImage: _profileImageBase64 != null
                          ? MemoryImage(base64Decode(_profileImageBase64!))
                          : const AssetImage("assets/default-avatar.png") as ImageProvider,
                    ),
                  ),
                  const SizedBox(height: 20),

                  _input("ຊື່", (v) => name = v),
                  _input("ອາຍຸ", (v) => age = int.tryParse(v) ?? 0, number: true),
                  _input("ບ້ານ", (v) => village = v),
                  _input("ເມືອງ", (v) => city = v),
                  _input("ແຂວງ", (v) => province = v),
                  _input("ເບີໂທ (เริ่ม 20...)", (v) => phone = v, number: true),
                  _input("ອີເມລ", (v) => email = v),
                  _input("ລະຫັດຜ່ານ", (v) => password = v, password: true),

                  const SizedBox(height: 20),

                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                        backgroundColor: primary, padding: const EdgeInsets.symmetric(vertical: 14)),
                    onPressed: isLoading ? null : _sendOtp,
                    child: const Text("ສົ່ງ OTP", style: TextStyle(fontSize: 18)),
                  ),
                ],
              ),
            ),
          ),

          if (isLoading)
            Container(
              color: Colors.black.withOpacity(0.3),
              child: const Center(child: SpinKitWaveSpinner(color: Colors.teal, size: 70)),
            ),
        ],
      ),
    );
  }

  Widget _input(String label, Function(String) onChanged,
      {bool number = false, bool password = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        obscureText: password,
        keyboardType: number ? TextInputType.number : TextInputType.text,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
        validator: (v) => v!.isEmpty ? "ກະລຸນາປ້ອນ $label" : null,
        onChanged: onChanged,
      ),
    );
  }
}
