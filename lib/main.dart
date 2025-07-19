// ignore_for_file: depend_on_referenced_packages

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:islamic/constant.dart';
import 'package:islamic/screens/SplashScreen.dart';
import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:islamic/services/notifications_services.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SharedPreferences prefs = await SharedPreferences.getInstance();
  bool isNotificationOn = (prefs.getBool('isNotificationOn') ?? true);
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent, // لجعل شريط الحالة شفافًا
    statusBarBrightness: Brightness.light,
    systemNavigationBarContrastEnforced: false,
    systemStatusBarContrastEnforced: false,
    statusBarIconBrightness: Brightness.light, // لجعل أيقونات شريط الحالة داكنة
    systemNavigationBarColor: Colors.transparent, // لجعل شريط التنقل شفافًا
    systemNavigationBarIconBrightness:
        Brightness.dark, // لجعل أيقونات شريط التنقل داكنة
  ));
  AwesomeNotifications().initialize(
    'resource://drawable/res_app_icon', // App icon resource
    [
      NotificationChannel(
        channelKey: 'high_importance_channel',
        channelName: 'Important Notifications',
        channelDescription: 'Reminder notifications',
        defaultColor: kPrimaryColor,
        ledColor: Colors.white,
        channelShowBadge: true,
        vibrationPattern: highVibrationPattern,
        importance: NotificationImportance.Max,
      )
    ],
  );
  // Request permissions
  await AwesomeNotifications().isNotificationAllowed().then((isAllowed) async {
    if (!isAllowed) {
      await AwesomeNotifications().requestPermissionToSendNotifications();
    }
  });
  if (isNotificationOn) {
    NotificationService.scheduleNotification();
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    NotificationService.eventListenerCallback(context);

    return MaterialApp(
      debugShowCheckedModeBanner: false,

      title: 'اّيات القراّن الكريم',
      theme: ThemeData(
        primaryColor: kPrimaryColor,
        textTheme: GoogleFonts.tajawalTextTheme(Theme.of(context).textTheme),
        colorScheme:
            ColorScheme.fromSwatch().copyWith(secondary: kPrimaryColor),
        canvasColor: kBackgroundColor,
        cardColor: kBackgroundColor,
        textSelectionTheme:
            const TextSelectionThemeData(cursorColor: kPrimaryColor),
      ),
      // Arabic RTL
      localizationsDelegates: const [
        GlobalCupertinoLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
      supportedLocales: const [Locale("ar", "AE")],
      locale: const Locale("ar", "AE"),

      home: const SplashScreen(),
    );
  }
}
