import 'package:flutter/material.dart';

class MaidHistoryTab extends StatelessWidget {
  const MaidHistoryTab({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: 10,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (_, i) {
        return ListTile(
          leading: const Icon(Icons.history),
          title: Text('ວຽກທີ່ຮັບແລ້ວ #$i'),
          subtitle: const Text('ສຳເລັດ · ໄດ້ຮັບຄະແນນ 5.0'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () {},
        );
      },
    );
  }
}