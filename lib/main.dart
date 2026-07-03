import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'firebase_messaging_background.dart';
import 'firebase_options.dart';
import 'screens/auth/auth_gate.dart';
import 'services/alert_service.dart';
import 'services/auth_service.dart';
import 'services/family_service.dart';
import 'services/location_service.dart';
import 'services/notification_service.dart';
import 'services/place_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  final notificationService = NotificationService();
  await notificationService.initialize();

  runApp(FamilyLocatorApp(notificationService: notificationService));
}

class FamilyLocatorApp extends StatelessWidget {
  const FamilyLocatorApp({super.key, required this.notificationService});

  final NotificationService notificationService;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<NotificationService>.value(value: notificationService),
        ChangeNotifierProvider.value(value: notificationService.router),
        ChangeNotifierProvider(create: (_) => AuthService()),
        ChangeNotifierProvider(create: (_) => FamilyService()),
        ChangeNotifierProvider(create: (_) => LocationService()),
        ChangeNotifierProvider(create: (_) => PlaceService()),
        ChangeNotifierProvider(create: (_) => AlertService()),
      ],
      child: MaterialApp(
        title: 'FamilyHub',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: const AuthGate(),
      ),
    );
  }
}
