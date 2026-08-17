import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app.dart';
import 'core/storage/prefs.dart';
import 'data/repositories/tafseer_repository.dart';
import 'services/notifications_services.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Prefs.init();
  await NotificationService.initialize();

  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarContrastEnforced: false,
      systemStatusBarContrastEnforced: false,
    ),
  );
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Decode the tafsir asset off the critical path so the first ayah tap is
  // instant instead of waiting on a 1 MB parse.
  TafseerRepository.instance.warmUp();

  runApp(const IslamicApp());
}
