import 'dart:io';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:islamic/core/storage/prefs.dart';
import 'package:islamic/services/notifications_services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;

/// Notification checks, ordered so a failure says *which* half broke:
/// posting a notification, or the OS alarm that is supposed to trigger it.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  final plugin = FlutterLocalNotificationsPlugin();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await Prefs.init();
    await NotificationService.initialize();
    await NotificationService.cancelAll();
  });

  /// Android can be granted from the test; iOS pops a system dialog that only
  /// a human can dismiss, so there we only proceed if permission already
  /// exists. Requesting it unattended would hang the run forever.
  Future<bool> permitted() async {
    if (Platform.isAndroid) return NotificationService.ensurePermission();
    return NotificationService.isAllowed();
  }

  testWidgets('the plugin initialises on this platform', (tester) async {
    expect(
      NotificationService.isReady,
      isTrue,
      reason: 'platform setup failed — check the notification icon resource',
    );
  });

  testWidgets(
    'posting a notification reaches the shade',
    (tester) async {
      if (!await permitted()) {
        markTestSkipped('notifications not granted on this device');
        return;
      }

      // No alarm involved: this is purely "can we display anything at all".
      await plugin.show(
        id: 9900,
        title: 'تذكير',
        body: 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ',
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            NotificationService.athkarChannel,
            'تذكير بالأذكار',
          ),
          iOS: DarwinNotificationDetails(),
        ),
      );

      var delivered = false;
      for (var i = 0; i < 10 && !delivered; i++) {
        await Future<void>.delayed(const Duration(seconds: 1));
        final active = await plugin.getActiveNotifications();
        delivered = active.any((n) => n.id == 9900);
      }

      expect(delivered, isTrue, reason: 'the notification never displayed');
      await plugin.cancel(id: 9900);
    },
    timeout: const Timeout(Duration(minutes: 1)),
  );

  testWidgets(
    'an exact alarm fires and posts its notification',
    (tester) async {
      if (!await permitted()) {
        markTestSkipped('notifications not granted on this device');
        return;
      }

      await plugin.zonedSchedule(
        id: 9901,
        title: 'تذكير',
        body: 'أَلَا بِذِكْرِ اللَّهِ تَطْمَئِنُّ الْقُلُوبُ',
        scheduledDate: tz.TZDateTime.now(
          tz.local,
        ).add(const Duration(seconds: 8)),
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            NotificationService.athkarChannel,
            'تذكير بالأذكار',
          ),
          iOS: DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      );

      expect(
        (await plugin.pendingNotificationRequests()).map((n) => n.id),
        contains(9901),
        reason: 'the OS did not accept the schedule',
      );

      var delivered = false;
      for (var i = 0; i < 60 && !delivered; i++) {
        await Future<void>.delayed(const Duration(seconds: 2));
        final active = await plugin.getActiveNotifications();
        delivered = active.any((n) => n.id == 9901);
      }

      expect(
        delivered,
        isTrue,
        reason: 'the alarm never produced a notification',
      );
      await plugin.cancelAll();
    },
    timeout: const Timeout(Duration(minutes: 3)),
  );

  testWidgets('the athkar queue is built and cleared correctly', (
    tester,
  ) async {
    if (!await permitted()) {
      markTestSkipped('notifications not granted on this device');
      return;
    }

    await NotificationService.syncAthkarReminders(
      enabled: true,
      intervalMinutes: 15,
    );
    final pending = await NotificationService.pending();
    expect(pending, isNotEmpty);
    expect(pending.every((n) => (n.body ?? '').isNotEmpty), isTrue);

    await NotificationService.syncAthkarReminders(
      enabled: false,
      intervalMinutes: 15,
    );
    expect(await NotificationService.pending(), isEmpty);
  });
}
