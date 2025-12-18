import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../auth/shared/otp_page.dart';

class MaidRegisterPage extends StatefulWidget {
  const MaidRegisterPage({super.key});

  @override
  State<MaidRegisterPage> createState() => _MaidRegisterPageState();
}

class _MaidRegisterPageState extends State<MaidRegisterPage> {
  final _formKey = GlobalKey<FormState>();

  String name = '', email = '', password = '', phone = '';
  String village = '', city = '', province = '';
  String? experience = '';
  List<String> skills = [];
  int age = 0;

  bool loading = false;
  String? _profileImageBase64;

  Future<void> _pickImage() async {
    final img = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 40);
    if (img == null) return;

    final bytes = await img.readAsBytes();
    setState(() => _profileImageBase64 = base64Encode(bytes));
  }

  Future<void> _sendOtp() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => loading = true);

    try {
      await FirebaseAuth.instance.verifyPhoneNumber(
        phoneNumber: "+856$phone",
        verificationCompleted: (_) {},
        verificationFailed: (e) {
          setState(() => loading = false);
          _toast(e.message ?? "Firebase Error");
        },
        codeSent: (verificationId, _) {
          setState(() => loading = false);

          /// 🔥 ส่งข้อมูลและ verificationId ไปหน้า OTP
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => OtpPage(
                verificationId: verificationId,
                registerData: {
                  "role": "maid",
                  "name": name,
                  "email": email,
                  "password": password,
                  "phone": "+856$phone",
                  "age": age,
                  "village": village,
                  "city": city,
                  "province": province,
                  "experience": experience,
                  "skills": skills,
                  "profile_image": _profileImageBase64,
                },
              ),
            ),
          );
        },
        codeAutoRetrievalTimeout: (_) {},
      );
    } catch (e) {
      setState(() => loading = false);
      _toast("OTP Error: $e");
    }
  }

  void _toast(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  InputDecoration _dec(String label) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final avatar = _profileImageBase64 != null
        ? MemoryImage(base64Decode(_profileImageBase64!))
        : const AssetImage("assets/default-avatar.png") as ImageProvider;

    return Scaffold(
      appBar: AppBar(title: const Text("ສະໝັກແມ່ບ້ານ"), backgroundColor: Colors.teal),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  GestureDetector(
                    onTap: _pickImage,
                    child: CircleAvatar(radius: 50, backgroundImage: avatar),
                  ),
                  const SizedBox(height: 20),

                  _field("ຊື່ແມ່ບ້ານ", (v) => name = v),
                  _field("ອາຍຸ", (v) => age = int.tryParse(v) ?? 0, number: true),
                  _field("ບ້ານ", (v) => village = v),
                  _field("ເມືອງ", (v) => city = v),
                  _field("ແຂວງ", (v) => province = v),
                  _field("ເບີໂທ (20xxx)", (v) => phone = v, number: true),
                  _field("ອີເມລ (.com)", (v) => email = v),
                  _field("ລະຫັດຜ່ານ", (v) => password = v, password: true),
                  _field("ປະສົບການ (ປີ)", (v) => experience = v),
                  _field("ທັກສະ (ແຍກ ,)", (v) => skills = v.split(",")),

                  const SizedBox(height: 20),

                  ElevatedButton(
                    onPressed: loading ? null : _sendOtp,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.teal,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: const Text("ສົ່ງ OTP", style: TextStyle(fontSize: 18)),
                  ),
                ],
              ),
            ),
          ),

          if (loading)
            Container(
              color: Colors.black.withOpacity(0.3),
              child: const Center(
                child: SpinKitWaveSpinner(color: Colors.teal, size: 70),
              ),
            )
        ],
      ),
    );
  }

  Widget _field(String label, Function(String) onChanged,
      {bool number = false, bool password = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        obscureText: password,
        keyboardType: number ? TextInputType.number : TextInputType.text,
        decoration: _dec(label),
        onChanged: onChanged,
        validator: (v) => v!.isEmpty ? "ກະລຸນາປ້ອນ $label" : null,
      ),
    );
  }
}
