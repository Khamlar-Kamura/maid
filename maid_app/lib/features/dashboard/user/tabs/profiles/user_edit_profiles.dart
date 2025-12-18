import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image_cropper/image_cropper.dart';

import 'package:maid_app/features/dashboard/user/tabs/profiles/user_profiles_service.dart';

class UserEditProfilePage extends StatefulWidget {
  const UserEditProfilePage({super.key});

  @override
  State<UserEditProfilePage> createState() => _UserEditProfilePageState();
}

class _UserEditProfilePageState extends State<UserEditProfilePage> {
  final _formKey = GlobalKey<FormState>();

  final _fullNameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _dobCtrl = TextEditingController(); // YYYY-MM-DD

  bool _loading = true;
  bool _saving = false;

  File? _avatarFile;        // รูปจากเครื่อง
  String? _avatarUrl;       // URL จาก backend

  final MaterialColor teal = Colors.teal;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  @override
  void dispose() {
    _fullNameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _dobCtrl.dispose();
    super.dispose();
  }

  /// =========================
  /// LOAD PROFILE
  /// =========================
  Future<void> _loadProfile() async {
    try {
      final data = await UserProfileService.getProfile();
      final profile = data['profile'] ?? {};

      _fullNameCtrl.text = profile['full_name'] ?? '';
      _emailCtrl.text    = profile['email'] ?? '';
      _phoneCtrl.text    = profile['phone'] ?? '';
      _dobCtrl.text      = profile['date_of_birth'] ?? '';
      _avatarUrl         = profile['avatar_url'];
    } catch (_) {
      _showError('ດຶງຂໍ້ມູນບໍ່ສຳເລັດ');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  /// =========================
  /// PICK + CROP + UPLOAD AVATAR
  /// =========================
  Future<void> _pickAvatar() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);

    if (picked == null) return;

    final cropped = await ImageCropper().cropImage(
      sourcePath: picked.path,
      aspectRatio: const CropAspectRatio(ratioX: 1, ratioY: 1),
      uiSettings: [
        AndroidUiSettings(
          toolbarTitle: 'Crop Avatar',
          toolbarColor: teal,
          toolbarWidgetColor: Colors.white,
          hideBottomControls: true,
        ),
        IOSUiSettings(
          title: 'Crop Avatar',
        ),
      ],
    );

    if (cropped == null) return;

    final file = File(cropped.path);

    try {
      setState(() => _saving = true);

      final url = await UserProfileService.uploadAvatar(file);

      setState(() {
        _avatarFile = file;
        _avatarUrl = url;
      });
    } catch (_) {
      _showError('ອັບໂຫຼດຮູບບໍ່ສຳເລັດ');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  /// =========================
  /// SAVE PROFILE
  /// =========================
  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);

    try {
      await UserProfileService.updateProfile({
        'full_name': _fullNameCtrl.text.trim(),
        'date_of_birth':
            _dobCtrl.text.trim().isEmpty ? null : _dobCtrl.text.trim(),
        'avatar_url': _avatarUrl,
      });

      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (_) {
      _showError('ບັນທຶກບໍ່ສຳເລັດ');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  /// =========================
  /// UI
  /// =========================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: teal,
        title: const Text('ແກ້ໄຂໂປຣໄຟລ໌'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  /// ===== Avatar =====
                  GestureDetector(
                    onTap: _saving ? null : _pickAvatar,
                    child: Stack(
                      alignment: Alignment.bottomRight,
                      children: [
                        CircleAvatar(
                          radius: 48,
                          backgroundColor: teal.shade100,
                          backgroundImage: _avatarFile != null
                              ? FileImage(_avatarFile!)
                              : (_avatarUrl != null
                                  ? NetworkImage(_avatarUrl!)
                                      as ImageProvider
                                  : null),
                          child: (_avatarFile == null && _avatarUrl == null)
                              ? const Icon(Icons.person, size: 48)
                              : null,
                        ),
                        CircleAvatar(
                          radius: 16,
                          backgroundColor: teal,
                          child: const Icon(
                            Icons.camera_alt,
                            size: 16,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  /// ===== FORM =====
                  Card(
                    elevation: 3,
                    shadowColor: teal.withOpacity(0.15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          children: [
                            _input(
                              label: 'ຊື່ເຕັມ',
                              controller: _fullNameCtrl,
                              required: true,
                            ),
                            _input(
                              label: 'ອີເມວ',
                              controller: _emailCtrl,
                              enabled: false,
                            ),
                            _input(
                              label: 'ເບີໂທ',
                              controller: _phoneCtrl,
                              enabled: false,
                            ),
                            _input(
                              label: 'ວັນເກີດ (YYYY-MM-DD)',
                              controller: _dobCtrl,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 28),

                  /// ===== SAVE BUTTON =====
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _saving ? null : _save,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: teal,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: _saving
                          ? const SizedBox(
                              height: 22,
                              width: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text(
                              'ບັນທຶກຂໍ້ມູນ',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _input({
    required String label,
    required TextEditingController controller,
    bool required = false,
    bool enabled = true,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: controller,
        enabled: enabled,
        validator: required
            ? (v) => v == null || v.trim().isEmpty ? 'ຈຳເປັນ' : null
            : null,
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: enabled ? Colors.white : Colors.grey.shade100,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: Colors.red.shade400,
        content: Text(msg),
      ),
    );
  }
}