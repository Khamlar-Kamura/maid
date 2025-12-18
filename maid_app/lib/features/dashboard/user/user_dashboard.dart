import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'user_dashboard_controller.dart';
import 'tabs/profiles/user_profiles_controller.dart';

class UserDashboard extends StatelessWidget {
  const UserDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => UserDashboardController(),
        ),
        ChangeNotifierProvider(
          create: (_) => UserProfilesController(),
        ),
      ],
      child: const _UserDashboardView(),
    );
  }
}

class _UserDashboardView extends StatelessWidget {
  const _UserDashboardView();

  @override
  Widget build(BuildContext context) {
    final dashboard = context.watch<UserDashboardController>();
    final teal = Colors.teal;

    return Scaffold(
      appBar: AppBar(
        title: Text(dashboard.title),
      ),
      body: dashboard.pages[dashboard.currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: dashboard.currentIndex,
        onTap: dashboard.changeTab,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: teal,
        unselectedItemColor: Colors.grey.shade600,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_outlined), label: 'ໜ້າຫຼັກ'),
          BottomNavigationBarItem(icon: Icon(Icons.cleaning_services_outlined), label: 'ແມ່ບ້ານ'),
          BottomNavigationBarItem(icon: Icon(Icons.chat_bubble_outline), label: 'ແຊັດ'),
          BottomNavigationBarItem(icon: Icon(Icons.work_outline), label: 'ວຽກງານ'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'ໂປຣໄຟລ໌'),
        ],
      ),
    );
  }
}