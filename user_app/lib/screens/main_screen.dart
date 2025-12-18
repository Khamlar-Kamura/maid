// lib/screens/main_screen.dart

import 'package:flutter/material.dart';
import 'user_dashboard.dart';
import 'Booking_history.dart';

class MainScreen extends StatefulWidget {
  final Map<String, dynamic> userData;
  final String token;

  const MainScreen({
    super.key,
    required this.userData,
    required this.token,
  });

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  List<Widget> get _pages => <Widget>[
        HomeScreen(token: widget.token),

        UserDashboard(
          userData: widget.userData,
          token: widget.token,
        ),

        const Center(child: Text('ຂໍ້ຄວາມ', style: TextStyle(fontSize: 18))),
        const Center(child: Text('ຮ້ານຄ້າ', style: TextStyle(fontSize: 18))),
        const Center(child: Text('ໂປຣໄຟລ໌', style: TextStyle(fontSize: 18))),
      ];

  void _onItemTapped(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: _pages[_selectedIndex],

      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: Colors.teal,
        unselectedItemColor: Colors.grey.shade600,
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        elevation: 6,

        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'ໜ້າຫຼັກ',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_today),
            label: 'ການຈອງ',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.chat_bubble),
            label: 'ຂໍ້ຄວາມ',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.storefront),
            label: 'ຮ້ານຄ້າ',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'ໂປຣໄຟລ໌',
          ),
        ],
      ),
    );
  }
}
