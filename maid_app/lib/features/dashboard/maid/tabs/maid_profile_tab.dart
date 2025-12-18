import 'package:flutter/material.dart';

class MaidProfileTab extends StatelessWidget {
  const MaidProfileTab({super.key});

  @override
  Widget build(BuildContext context) {
    final teal = Colors.teal;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const CircleAvatar(radius: 36, child: Icon(Icons.person, size: 36)),
        const SizedBox(height: 12),
        const Center(child: Text('ແມ່ບ້ານ')),
        const SizedBox(height: 20),
        ListTile(
          leading: Icon(Icons.edit, color: teal),
          title: const Text('ແກ້ໄຂໂປຣໄຟລ໌'),
          onTap: () {},
        ),
        const Divider(),
        ListTile(
          leading: Icon(Icons.settings, color: teal),
          title: const Text('ຕັ້ງຄ່າ'),
          onTap: () {},
        ),
        ListTile(
          leading: Icon(Icons.logout, color: teal),
          title: const Text('ອອກຈາກລະບົບ'),
          onTap: () {},
        ),
      ],
    );
  }
}