import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

// Screens
import 'screens/splash/splash.dart';
import 'screens/welcome/welcome_page.dart';

// User Auth
import 'auth/user/user_login.dart';
import 'auth/user/user_register.dart';

// Maid Auth
import 'auth/maid/maid_login.dart';
import 'auth/maid/maid_register.dart';

// Shared OTP Page
import 'auth/shared/otp_page.dart';

// Homes
import 'screens/main_screen.dart'; // user home
import 'screens/maid_dashboard.dart'; // maid home

final RouteObserver<ModalRoute> routeObserver = RouteObserver<ModalRoute>();
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  // Request notification permission
  if (Platform.isIOS) {
    await FirebaseMessaging.instance.requestPermission(alert: true, badge: true, sound: true);
  } else {
    await FirebaseMessaging.instance.requestPermission();
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Maid App',
      debugShowCheckedModeBanner: false,
      navigatorKey: navigatorKey,
      navigatorObservers: [routeObserver],
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        fontFamily: 'Phetsarath',
      ),
      // Language
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('en', ''),
        Locale('lo', 'LA'),
      ],
      initialRoute: '/',
      onGenerateRoute: (settings) {
        final args = settings.arguments;

        switch (settings.name) {
          /* --------------------- SPLASH --------------------- */
          case '/':
            return MaterialPageRoute(
              builder: (_) => SplashScreen(
                onFinish: () => Navigator.of(_).pushReplacementNamed('/welcome'),
              ),
            );

          /* --------------------- WELCOME --------------------- */
          case '/welcome':
            return MaterialPageRoute(builder: (_) => const WelcomePage());

          /* --------------------- USER AUTH --------------------- */
          case '/login/user':
            return MaterialPageRoute(builder: (_) => const LoginPage());

          case '/register/user':
            return MaterialPageRoute(builder: (_) => const RegisterPage());

          /* --------------------- MAID AUTH --------------------- */
          case '/login/maid':
            return MaterialPageRoute(builder: (_) => const MaidLoginPage());

          case '/register/maid':
            return MaterialPageRoute(builder: (_) => const MaidRegisterPage());

          /* ---------------------- OTP ---------------------- */
          case '/otp':
            try {
              final map = (args is Map<String, dynamic>) ? args : <String, dynamic>{};
              final verificationId = (map['verificationId'] ?? "") as String;
              final registerData = (map['registerData'] ?? <String, dynamic>{}) as Map<String, dynamic>;

              if (verificationId.isEmpty) {
                return MaterialPageRoute(
                  builder: (_) => const Scaffold(
                    body: Center(child: Text("❌ Missing verificationId")),
                  ),
                );
              }

              return MaterialPageRoute(
                builder: (_) => OtpPage(
                  verificationId: verificationId,
                  registerData: registerData,
                ),
              );
            } catch (e) {
              return MaterialPageRoute(
                builder: (_) => Scaffold(
                  body: Center(child: Text("❌ OTP route args error: $e")),
                ),
              );
            }

          /* -------------------- USER HOME -------------------- */
          case '/home/user':
            {
              final map = (args is Map<String, dynamic>) ? args : <String, dynamic>{};
              return MaterialPageRoute(
                builder: (_) => MainScreen(
                  userData: map['userData'],
                  token: map['token'],
                ),
              );
            }

          /* -------------------- MAID HOME -------------------- */
          case '/home/maid':
            return MaterialPageRoute(builder: (_) => const MaidDashboardScreen());

          /* -------------------- ERROR PAGE -------------------- */
          default:
            return MaterialPageRoute(
              builder: (_) => const Scaffold(
                body: Center(
                  child: Text(
                    "❌ Route not found",
                    style: TextStyle(fontSize: 18, color: Colors.red),
                  ),
                ),
              ),
            );
        }
      },
    );
  }
}