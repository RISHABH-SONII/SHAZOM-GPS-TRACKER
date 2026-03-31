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
  debugPrint('Firebase: Background message received - ${message.messageId}');
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Set portrait orientation
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);

  // Initialize SharedPreferences FIRST (fastest)
  await SharedPrefHelper.init();

  // Run app immediately - initialize heavy services in background
  runApp(const MyApp());

  // Initialize Firebase in background (non-blocking for UI)
  _initializeFirebaseInBackground();
}

/// Initialize Firebase and notifications after app starts
Future<void> _initializeFirebaseInBackground() async {
  try {
    // Firebase initialization
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    // Awesome Notifications
    await AwesomeNotificationService.initialize();

    // Set up Firebase messaging
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

    // Foreground messages
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      debugPrint('FCM onMessage -> id=${message.messageId}');
      AwesomeNotificationService.showNotificationFromFCM(
        title: message.notification?.title ?? 'SHAZCOM FIJI',
        body: message.notification?.body ?? 'You have a new notification',
        data: Map<String, String>.from(message.data),
      );
    });

    // Message opened from background
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      debugPrint('FCM: Background message opened - ${message.data}');
    });

    // Message opened from terminated state
    final initialMessage = await FirebaseMessaging.instance.getInitialMessage();
    if (initialMessage != null) {
      debugPrint('FCM: App opened from terminated state - ${initialMessage.data}');
    }

    debugPrint('✅ Firebase initialized successfully');
  } catch (e) {
    debugPrint('❌ Firebase initialization error: $e');
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final botToastBuilder = BotToastInit();

    // Determine initial route
    final initialRoute = (SharedPrefHelper.isLoggedIn() ?? false)
        ? Routes.dashBoardScreen
        : Routes.loginScreen;

    debugPrint(initialRoute == Routes.dashBoardScreen
        ? "User Logged In Already"
        : "User Needs To Login Again");

    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SHAZCOM GPS',

      // Set default font family for better performance
      theme: ThemeData(
        fontFamily: 'Poppins-Regular',
        useMaterial3: true,
      ),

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
