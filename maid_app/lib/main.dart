import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'features/dashboard/user/tabs/profiles/address/location/location_controller.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp();
    final app = Firebase.app();
    debugPrint('[Firebase] app=${app.name} options=${app.options}');

    final settings = await FirebaseMessaging.instance.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: true,
    );
    debugPrint('[FCM] permission status: ${settings.authorizationStatus}');
  } catch (e) {
    debugPrint('[Firebase] initializeApp failed: $e');
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => LocationController(),
        ),
      ],
      child: const MaidApp(),
    ),
  );
}