import 'package:flutter/material.dart';

class MaidJobsTab extends StatelessWidget {
  const MaidJobsTab({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: 8,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (_, i) {
        return ListTile(
          leading: const Icon(Icons.assignment_outlined),
          title: Text('ວຽກງານ #$i'),
          subtitle: const Text('ສະຖານະ: ລໍຖ້າຮັບວຽກ'),
          trailing: FilledButton(onPressed: () {}, child: const Text('ຮັບວຽກ')),
        );
      },
    );
  }
}