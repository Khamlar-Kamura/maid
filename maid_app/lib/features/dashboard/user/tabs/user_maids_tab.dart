import 'package:flutter/material.dart';

class MaidsTab extends StatelessWidget {
  const MaidsTab({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: 10,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (_, i) {
        return ListTile(
          leading: const CircleAvatar(child: Icon(Icons.person)),
          title: Text('ແມ່ບ້ານ #$i'),
          subtitle: const Text('ຄະແນນ 4.8 · ປະສົບການ 2 ປີ'),
          trailing: FilledButton(onPressed: () {}, child: const Text('ຈ້າງ')),
        );
      },
    );
  }
}