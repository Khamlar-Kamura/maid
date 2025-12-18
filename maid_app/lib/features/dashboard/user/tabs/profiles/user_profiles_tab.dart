import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'user_profiles_controller.dart';
import 'user_edit_profiles.dart';
import 'address/address.dart';

class UserProfileTab extends StatefulWidget {
  const UserProfileTab({super.key});

  @override
  State<UserProfileTab> createState() => _UserProfileTabState();
}

class _UserProfileTabState extends State<UserProfileTab> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      context.read<UserProfilesController>().loadProfile();
    });
  }

  /// =========================
  /// SHOW AVATAR PREVIEW
  /// =========================
  void _showAvatarPreview(BuildContext context, String avatarUrl) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.black,
        child: Stack(
          children: [
            Center(
              child: InteractiveViewer(
                child: Image.network(avatarUrl),
              ),
            ),
            Positioned(
              top: 8,
              right: 8,
              child: IconButton(
                icon: const Icon(Icons.close, color: Colors.white),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final teal = Colors.teal;

    return Consumer<UserProfilesController>(
      builder: (context, controller, _) {
        if (controller.loading) {
          return const Center(child: CircularProgressIndicator());
        }

        final profile = controller.profile;
        final String? avatarUrl = profile?['avatar_url'];

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            /// =========================
            /// PROFILE HEADER
            /// =========================
            Center(
              child: Column(
                children: [
                  GestureDetector(
                    onTap: avatarUrl != null && avatarUrl.isNotEmpty
                        ? () => _showAvatarPreview(context, avatarUrl)
                        : null,
                    child: CircleAvatar(
                      radius: 42,
                      backgroundColor: teal.shade100,
                      backgroundImage: avatarUrl != null && avatarUrl.isNotEmpty
                          ? NetworkImage(avatarUrl)
                          : null,
                      child: avatarUrl == null || avatarUrl.isEmpty
                          ? const Icon(Icons.person, size: 42)
                          : null,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    profile?['full_name'] ?? 'ບໍ່ມີຊື່',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _basicInfo(Icons.phone, profile?['phone']),
                  _basicInfo(Icons.email, profile?['email']),
                  _basicInfo(
                    Icons.cake,
                    profile?['age'] != null ? '${profile!['age']} ປີ' : null,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),
            const Divider(),

            /// =========================
            /// MENU
            /// =========================
            ListTile(
              leading: Icon(Icons.edit, color: teal),
              title: const Text('ແກ້ໄຂໂປຣໄຟລ໌'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () async {
                final updated = await Navigator.push<bool>(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const UserEditProfilePage(),
                  ),
                );
                if (updated == true && mounted) {
                  context.read<UserProfilesController>().loadProfile();
                }
              },
            ),

            ListTile(
              leading: Icon(Icons.location_on, color: teal),
              title: const Text('ຈັດການທີ່ຢູ່'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                // TODO: ไปหน้า ManageAddressPage
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (ctx) => ChangeNotifierProvider.value(
                      value: context.read<UserProfilesController>(),
                      child: const UserAddressesPage(),
                    ),
                  ),
                );
              },
            ),

            const Divider(),

            /// =========================
            /// LOGOUT
            /// =========================
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text('ອອກຈາກລະບົບ'),
              onTap: () async {
                await context.read<UserProfilesController>().logout();
                if (!context.mounted) return;
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  '/user/login',
                  (_) => false,
                );
              },
            ),
          ],
        );
      },
    );
  }

  Widget _basicInfo(IconData icon, String? value) {
    if (value == null || value.isEmpty) return const SizedBox();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 16, color: Colors.grey),
          const SizedBox(width: 6),
          Text(value, style: TextStyle(color: Colors.grey.shade700)),
        ],
      ),
    );
  }
}
