import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'features/splash/splash_screen.dart';
import 'state/bookmarks_controller.dart';
import 'state/khatmah_controller.dart';
import 'state/prayer_controller.dart';
import 'state/settings_controller.dart';
import 'state/tasbih_controller.dart';

class IslamicApp extends StatelessWidget {
  const IslamicApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SettingsController()),
        ChangeNotifierProvider(create: (_) => BookmarksController()),
        ChangeNotifierProvider(create: (_) => KhatmahController()),
        ChangeNotifierProvider(create: (_) => TasbihController()),
        // Prayer times depend on the chosen city and asr madhab, so the
        // controller is rebuilt through the settings it reads.
        ChangeNotifierProxyProvider<SettingsController, PrayerController>(
          create: (context) {
            final settings = context.read<SettingsController>();
            return PrayerController(settings.city, settings.hanafiAsr);
          },
          update: (_, settings, prayer) =>
              prayer!..update(settings.city, settings.hanafiAsr),
        ),
      ],
      child: Consumer<SettingsController>(
        builder: (context, settings, _) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'آيات · القرآن الكريم',
            themeMode: settings.themeMode,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: const [Locale('ar')],
            locale: const Locale('ar'),
            builder: (context, child) {
              // The whole app is Arabic, and text scaling is capped so the
              // mushaf layout cannot be broken by extreme system font sizes.
              // Readers who want larger Qur'anic text have a dedicated slider.
              final scale = MediaQuery.textScalerOf(
                context,
              ).clamp(minScaleFactor: 0.9, maxScaleFactor: 1.25);
              return Directionality(
                textDirection: TextDirection.rtl,
                child: MediaQuery(
                  data: MediaQuery.of(context).copyWith(textScaler: scale),
                  child: child ?? const SizedBox.shrink(),
                ),
              );
            },
            home: const SplashScreen(),
          );
        },
      ),
    );
  }
}
