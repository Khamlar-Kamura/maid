import 'package:flutter/material.dart';

import 'tabs/user_home_tab.dart';
import 'tabs/user_maids_tab.dart';
import 'tabs/user_chat_tab.dart';
import 'tabs/user_jobs_tab.dart';
import 'tabs/profiles/user_profiles_tab.dart';

class UserDashboardController extends ChangeNotifier {
  int _currentIndex = 0;
  int get currentIndex => _currentIndex;

  final List<Widget> pages = const [
    HomeTab(),
    MaidsTab(),
    ChatTab(),
    JobsTab(),
    UserProfileTab(),
  ];

  final List<String> titles = const [
    'ໜ້າຫຼັກ',
    'ແມ່ບ້ານທັງໝົດ',
    'ແຊັດ',
    'ວຽກງານ',
    'ໂປຣໄຟລ໌',
  ];

  String get title => titles[_currentIndex];

  void changeTab(int index) {
    if (index == _currentIndex) return;
    _currentIndex = index;
    notifyListeners();
  }
}