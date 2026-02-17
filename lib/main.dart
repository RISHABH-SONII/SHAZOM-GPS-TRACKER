import 'package:bot_toast/bot_toast.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get_navigation/src/root/get_material_app.dart';
import 'package:shazomgps/app/routes/app_pages.dart';
import 'package:shazomgps/app/utils/SharedPrefHelper.dart';

import 'app/services/awesome_notification_service.dart';
import 'firebase_options.dart';

/// Background message handler (must be top-level function)
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  print('Firebase: Background message received');
  print('Message ID: ${message.messageId}');
  print('Title: ${message.notification?.title}');
  print('Body: ${message.notification?.body}');
  print('Data: ${message.data}');

  // Background processing can be done here
  // Notification display is handled by Firebase automatically
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);

  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Initialize SharedPreferences
  await SharedPrefHelper.init();

  // Initialize Awesome Notification Service
  await AwesomeNotificationService.initialize();

  // Set up background message handler
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  // Handle foreground messages
  FirebaseMessaging.onMessage.listen((RemoteMessage message) {
    debugPrint('FCM onMessage -> id=${message.messageId}, data=${message.data}');
    print('FirebaseMessaging: Foreground message received');
    print('Message ID: ${message.messageId}');
    print('Title: ${message.notification?.title}');
    print('Body: ${message.notification?.body}');
    print('Data: ${message.data}');

    // Show notification using awesome_notifications (only title and body)
    AwesomeNotificationService.showNotificationFromFCM(
      title: message.notification?.title ?? 'SHAZCOM GPS',
      body: message.notification?.body ?? 'You have a new notification',
      data: Map<String, String>.from(message.data),
    );
  });

  // Handle notification opened from background
  FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
    print('FirebaseMessaging: Background message opened');
    print('Data: ${message.data}');

    // Routing is handled by AwesomeNotificationService automatically
  });

  // Handle notification opened from terminated state
  FirebaseMessaging.instance.getInitialMessage().then((RemoteMessage? message) {
    if (message != null) {
      print('FirebaseMessaging: App opened from terminated state');
      print('Data: ${message.data}');

      // Routing is handled by AwesomeNotificationService automatically
    }
  });

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    final botToastBuilder = BotToastInit();

    final initialRoute = (SharedPrefHelper.isLoggedIn() ?? false)
        ? Routes.dashBoardScreen
        : Routes.loginScreen;

    if (initialRoute == Routes.dashBoardScreen) {
      print("User Logged In Already");
    } else {
      print("User Needs To Login Again");
    }

    return GetMaterialApp(

      debugShowCheckedModeBanner: false,
      initialRoute: initialRoute,
      getPages: AppPages.routes,
      builder: (context, child) {
        child = botToastBuilder(context, child);
        return child;
      },
      navigatorObservers: [BotToastNavigatorObserver()],
    );
  }
}
