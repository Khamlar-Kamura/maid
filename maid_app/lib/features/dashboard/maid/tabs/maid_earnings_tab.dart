import 'package:flutter/material.dart';

class MaidEarningsTab extends StatelessWidget {
  const MaidEarningsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final teal = Colors.teal;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          elevation: 0,
          color: Colors.teal.withOpacity(0.08),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: const [
                Text('ລາຍໄດ້ປະຈຳອາທິດ', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                SizedBox(height: 8),
                Text('₭ 1,250,000', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        ListTile(
          leading: Icon(Icons.calendar_today, color: teal),
          title: const Text('ລາຍໄດ້ປະຈຳເດືອນ'),
          trailing: const Text('₭ 5,400,000'),
          onTap: () {},
        ),
        const Divider(),
        ListTile(
          leading: Icon(Icons.payments_outlined, color: teal),
          title: const Text('ປະຫວັດການຈ່າຍ'),
          onTap: () {},
        ),
      ],
    );
  }
}