import 'package:flutter/material.dart';
import 'features/auth/auth_user/user_login_page.dart';
import 'features/auth/auth_maid/maid_login_page.dart';
import 'features/auth/auth_user/user_register_page.dart';
import 'features/auth/auth_maid/maid_register_page.dart';
import 'features/dashboard/maid/maid_dashboard.dart';
import 'features/dashboard/user/user_dashboard.dart';
import 'package:provider/provider.dart';
import 'features/dashboard/user/tabs/profiles/address/location/location_controller.dart';


class MaidApp extends StatelessWidget {
  const MaidApp({super.key});

  @override
Widget build(BuildContext context) {
  FlutterError.onError = (details) {
    debugPrint('[FlutterError] ${details.exceptionAsString()}');
    debugPrint(details.stack?.toString());
  };

  final teal = Colors.teal;

  return MultiProvider(
    providers: [
      ChangeNotifierProvider(
        create: (_) => LocationController(),
      ),
      // 👉 ถ้ามี controller อื่น เพิ่มตรงนี้
    ],
    child: MaterialApp(
      title: 'Maid App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: 'PhetsarathOT',
        colorScheme: ColorScheme.fromSeed(
          seedColor: teal,
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: Colors.white,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: Colors.teal,
          elevation: 0,
        ),
      ),
      home: const AuthChooserPage(),
      navigatorObservers: [LoggingNavigatorObserver()],
      routes: {
        '/user/login': (_) => const UserLoginPage(),
        '/user/register': (_) => const UserRegisterPage(),
        '/user/dashboard': (_) => const UserDashboard(),
        '/maid/login': (_) => const MaidLoginPage(),
        '/maid/register': (_) => const MaidRegisterPage(),
        '/maid/dashboard': (_) => const MaidDashboard(),
      },
    ),
  );
}
}

class LoggingNavigatorObserver extends NavigatorObserver {
  @override
  void didPush(Route route, Route? previousRoute) {
    debugPrint('[Nav] push -> ${route.settings.name ?? route.runtimeType}');
  }

  @override
  void didPop(Route route, Route? previousRoute) {
    debugPrint('[Nav] pop <- ${route.settings.name ?? route.runtimeType}');
  }

  @override
  void didReplace({Route? newRoute, Route? oldRoute}) {
    debugPrint(
        '[Nav] replace ${oldRoute?.settings.name} -> ${newRoute?.settings.name}');
  }
}

class AuthChooserPage extends StatelessWidget {
  const AuthChooserPage({super.key});

  @override
  Widget build(BuildContext context) {
    final teal = Colors.teal;
    return Scaffold(
      appBar: AppBar(title: const Text('ເລືອກປະເພດບັນຊີ')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Card(
            elevation: 2,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('ເຈົ້າແມ່ນໃຜ?',
                      style:
                          TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      icon: const Icon(Icons.person_outline),
                      style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14)),
                      onPressed: () =>
                          Navigator.pushNamed(context, '/user/login'),
                      label: const Text('ຜູ້ໃຊ້'),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      icon: Icon(Icons.cleaning_services_outlined, color: teal),
                      style: OutlinedButton.styleFrom(
                          side: BorderSide(color: teal),
                          padding: const EdgeInsets.symmetric(vertical: 14)),
                      onPressed: () =>
                          Navigator.pushNamed(context, '/maid/login'),
                      label: const Text('ແມ່ບ້ານ',
                          style: TextStyle(color: Colors.teal)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: () {},
                    style: TextButton.styleFrom(foregroundColor: teal),
                    child: const Text('ມີບັນຊີ? ສະໝັກແມ່ບ້ານ'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
