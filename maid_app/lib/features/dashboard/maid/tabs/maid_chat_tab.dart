import 'package:flutter/material.dart';

class MaidChatTab extends StatelessWidget {
  const MaidChatTab({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: 6,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (_, i) {
        return ListTile(
          leading: const CircleAvatar(child: Icon(Icons.person)),
          title: Text('ສົນທະນາ #$i'),
          subtitle: const Text('ຂໍ້ຄວາມຫຼ້າສຸດ...'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () {},
        );
      },
    );
  }
}