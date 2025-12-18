import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class OtpPage extends StatefulWidget {
  const OtpPage({super.key, required this.phone});
  final String phone;

  @override
  State<OtpPage> createState() => _OtpPageState();
}

class _OtpPageState extends State<OtpPage> {
  final _formKey = GlobalKey<FormState>();
  final _smsController = TextEditingController();
  String? _verificationId;
  bool _sending = false;
  bool _verifying = false;

  @override
  void initState() {
    super.initState();
    _sendOtp();
  }

  @override
  void dispose() {
    _smsController.dispose();
    super.dispose();
  }

  void _showSnack(String msg, {Color? color}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: color),
    );
  }

  void _logFullError(Object e, StackTrace? st, {String where = ''}) {
    debugPrint('[OTP][ERR][$where] type=${e.runtimeType}');
    if (e is FirebaseAuthException) {
      debugPrint('[OTP][ERR][$where] code=${e.code} plugin=${e.plugin} message=${e.message}');
    } else {
      debugPrint('[OTP][ERR][$where] $e');
    }
    if (st != null) {
      debugPrint('[OTP][STACK][$where]\n$st');
    }
  }

  Future<void> _sendOtp() async {
    setState(() => _sending = true);
    try {
      final app = FirebaseAuth.instance.app;
      debugPrint('[OTP] Firebase appId=${app.options.appId} projectId=${app.options.projectId}');
      final phone = widget.phone.trim();
      debugPrint('[OTP] send to: $phone');
      if (!phone.startsWith('+')) {
        debugPrint('[OTP][WARN] phone is not in E.164 format, expected like +66xxxxxxxxx');
      }

      await FirebaseAuth.instance.verifyPhoneNumber(
        phoneNumber: phone,
        timeout: const Duration(minutes: 2),
        verificationCompleted: (PhoneAuthCredential credential) async {
          try {
            final userCred = await FirebaseAuth.instance.signInWithCredential(credential);
            // Force refresh ID token to avoid stale token issues
            final idToken = await userCred.user?.getIdToken(true);
            _showSnack('ยืนยันอัตโนมัติสำเร็จ', color: Colors.teal);
            debugPrint('[OTP] auto-verified. smsCodePresent=${credential.smsCode != null} refreshedToken=${idToken != null}');
            if (mounted) Navigator.of(context).maybePop(idToken);
          } catch (e, st) {
            _logFullError(e, st, where: 'verificationCompleted');
            _showSnack('ยืนยันอัตโนมัติล้มเหลว: $e', color: Colors.redAccent);
          }
        },
        verificationFailed: (FirebaseAuthException e) {
          _logFullError(e, StackTrace.current, where: 'verificationFailed');
          final hint = (e.code == 'internal-error')
              ? ' | ตรวจสอบ SHA-1/SHA-256, google-services.json/Info.plist, Recaptcha/Play Integrity และเวลาของเครื่อง'
              : '';
          _showSnack('ส่ง OTP ล้มเหลว: (${e.code}) ${e.message}$hint', color: Colors.redAccent);
        },
        codeSent: (String verificationId, int? resendToken) {
          setState(() => _verificationId = verificationId);
          debugPrint('[OTP] codeSent verificationId=$verificationId resendToken=$resendToken');
          _showSnack('ส่ง OTP แล้ว ไปยัง $phone', color: Colors.teal);
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          setState(() => _verificationId = verificationId);
          debugPrint('[OTP] autoRetrievalTimeout verificationId=$verificationId');
        },
      );
    } catch (e, st) {
      _logFullError(e, st, where: 'verifyPhoneNumber');
      _showSnack('เริ่มส่ง OTP ไม่สำเร็จ: $e', color: Colors.redAccent);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _verifyCode() async {
    if (_verificationId == null) {
      _showSnack('ยังไม่มีรหัสยืนยัน กรุณากดส่ง OTP', color: Colors.redAccent);
      return;
    }
    if (!_formKey.currentState!.validate()) return;
    setState(() => _verifying = true);
    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: _verificationId!,
        smsCode: _smsController.text.trim(),
      );
      final cred = await FirebaseAuth.instance.signInWithCredential(credential);
      // Force refresh to avoid "invalid token" due to stale ID token
      final idToken = await cred.user?.getIdToken(true);
      if (idToken != null) {
        _showSnack('ยืนยันเบอร์สำเร็จ', color: Colors.teal);
        if (mounted) {
          Navigator.of(context).pop(idToken);
        }
      } else {
        _showSnack('รับ Firebase ID Token ไม่สำเร็จ', color: Colors.redAccent);
      }
    } on FirebaseAuthException catch (e, st) {
      _logFullError(e, st, where: '_verifyCode');
      _showSnack('ยืนยันรหัสไม่สำเร็จ: (${e.code}) ${e.message}', color: Colors.redAccent);
    } catch (e, st) {
      _logFullError(e, st, where: '_verifyCode');
      _showSnack('ยืนยันรหัสไม่สำเร็จ: $e', color: Colors.redAccent);
    } finally {
      if (mounted) setState(() => _verifying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final teal = Colors.teal;
    return Scaffold(
      appBar: AppBar(title: const Text('ยืนยัน OTP')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Card(
            elevation: 2,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // show target phone for debugging
                    Text('ส่งไปยัง: ${widget.phone}',
                        style: const TextStyle(color: Colors.black54)),
                    const SizedBox(height: 8),
                    const Text('กรอกรหัส OTP ที่ได้รับทาง SMS'),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _smsController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: 'รหัส OTP',
                        prefixIcon: const Icon(Icons.sms_outlined),
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12)),
                        focusedBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: teal, width: 1.5),
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      validator: (v) => (v == null || v.trim().length < 4)
                          ? 'กรอกรหัสอย่างน้อย 4 หลัก'
                          : null,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: _sending ? null : _sendOtp,
                            style: OutlinedButton.styleFrom(
                                side: BorderSide(color: teal),
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14)),
                            child: _sending
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                        strokeWidth: 2))
                                : const Text('ส่ง OTP อีกครั้ง'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: FilledButton(
                            onPressed: _verifying ? null : _verifyCode,
                            style: FilledButton.styleFrom(
                                backgroundColor: teal,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14)),
                            child: _verifying
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                        strokeWidth: 2, color: Colors.white))
                                : const Text('ยืนยัน'),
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
    );
  }
}