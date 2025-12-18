import 'package:flutter/material.dart';

class JobsTab extends StatelessWidget {
  const JobsTab({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: 6,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (_, i) {
        return ListTile(
          leading: const Icon(Icons.assignment_outlined),
          title: Text('ວຽກງານ #$i'),
          subtitle: const Text('ສະຖານະ: ກຳລັງດຳເນີນ'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () {},
        );
      },
    );
  }
}