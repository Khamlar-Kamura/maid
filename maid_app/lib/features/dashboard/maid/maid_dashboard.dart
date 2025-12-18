import 'package:flutter/material.dart';
import 'tabs/maid_jobs_tab.dart';
import 'tabs/maid_chat_tab.dart';
import 'tabs/maid_earnings_tab.dart';
import 'tabs/maid_history_tab.dart';
import 'tabs/maid_profile_tab.dart';

class MaidDashboard extends StatefulWidget {
  const MaidDashboard({super.key});

  @override
  State<MaidDashboard> createState() => _MaidDashboardState();
}

class _MaidDashboardState extends State<MaidDashboard> {
  int _currentIndex = 0;

  final _pages = const [
    MaidJobsTab(),
    MaidChatTab(),
    MaidEarningsTab(),
    MaidHistoryTab(),
    MaidProfileTab(),
  ];

  @override
  Widget build(BuildContext context) {
    final teal = Colors.teal;
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: Text(_titleForIndex(_currentIndex))),
      body: _pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: teal,
        unselectedItemColor: Colors.grey.shade600,
        onTap: (i) => setState(() => _currentIndex = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.work_outline), label: 'ວຽກງານ'),
          BottomNavigationBarItem(icon: Icon(Icons.chat_bubble_outline), label: 'ແຊັດ'),
          BottomNavigationBarItem(icon: Icon(Icons.payments_outlined), label: 'ລາຍໄດ້'),
          BottomNavigationBarItem(icon: Icon(Icons.history), label: 'ປະຫວັດວຽກ'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'ໂປຣໄຟລ໌'),
        ],
      ),
    );
  }

  String _titleForIndex(int i) {
    switch (i) {
      case 0:
        return 'ວຽກງານ';
      case 1:
        return 'ແຊັດ';
      case 2:
        return 'ລາຍໄດ້';
      case 3:
        return 'ປະຫວັດວຽກ';
      case 4:
        return 'ໂປຣໄຟລ໌';
      default:
        return 'Maid App';
    }
  }
}