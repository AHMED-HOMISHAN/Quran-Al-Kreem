import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../core/theme/app_colors.dart';
import '../state/prayer_controller.dart';

/// Local notifications: rotating dhikr reminders and daily prayer alerts.
///
/// Runs on `flutter_local_notifications`. The previous engine
/// (`awesome_notifications`) registered its alarms with the OS but never
/// delivered them in testing, dragged sixteen OEM launcher-badge permissions
/// into the manifest, and forced the iOS minimum up to 15. This plugin also
/// ships its own boot receiver, so schedules are restored after a restart
/// without any work on our side.
abstract final class NotificationService {
  static const String athkarChannel = 'athkar_reminders';
  static const String prayerChannel = 'prayer_reminders';

  /// Id ranges are kept apart so one feature can be cancelled without
  /// disturbing the other.
  static const int _athkarIdBase = 1000;
  static const int _prayerIdBase = 2000;

  /// How many dhikr reminders to queue ahead. Each app launch tops this up.
  ///
  /// Deliberately modest: every entry is a real OS alarm, and queueing dozens
  /// at once both drains the battery and runs into NotificationManager's
  /// rate limiting.
  static const int _athkarBatchSize = 12;

  /// Reminders are suppressed between these hours so the phone stays quiet
  /// overnight.
  static const int _quietFromHour = 23;
  static const int _quietToHour = 5;

  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static bool _timeZoneReady = false;

  /// False when platform setup failed. Reminders are a convenience; if the
  /// plugin cannot start, the Qur'an, azkar and prayer times must still work,
  /// so every entry point below turns into a no-op rather than throwing.
  static bool _ready = false;

  static bool get isReady => _ready;

  static const List<String> athkar = [
    'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ، سُبْحَانَ اللَّهِ الْعَظِيمِ',
    'لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ',
    'أَسْتَغْفِرُ اللَّهَ الْعَظِيمَ الَّذِي لَا إِلَهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ وَأَتُوبُ إِلَيْهِ',
    'اللَّهُمَّ صَلِّ وَسَلِّمْ عَلَى نَبِيِّنَا مُحَمَّدٍ',
    'لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ',
    'حَسْبِيَ اللَّهُ لَا إِلَهَ إِلَّا هُوَ عَلَيْهِ تَوَكَّلْتُ وَهُوَ رَبُّ الْعَرْشِ الْعَظِيمِ',
    'رَبِّ اغْفِرْ لِي وَلِوَالِدَيَّ وَلِلْمُؤْمِنِينَ يَوْمَ يَقُومُ الْحِسَابُ',
    'اللَّهُمَّ إِنِّي أَسْأَلُكَ الْعَفْوَ وَالْعَافِيَةَ فِي الدُّنْيَا وَالْآخِرَةِ',
    'اللَّهُمَّ إِنِّي أَسْأَلُكَ عِلْمًا نَافِعًا وَرِزْقًا طَيِّبًا وَعَمَلًا مُتَقَبَّلًا',
    'اللَّهُمَّ يَا مُقَلِّبَ الْقُلُوبِ ثَبِّتْ قَلْبِي عَلَى دِينِكَ',
    'رَبِّ اشْرَحْ لِي صَدْرِي وَيَسِّرْ لِي أَمْرِي',
    'اللَّهُمَّ أَعِنِّي عَلَى ذِكْرِكَ وَشُكْرِكَ وَحُسْنِ عِبَادَتِكَ',
    'اللَّهُمَّ اكْفِنِي بِحَلَالِكَ عَنْ حَرَامِكَ وَأَغْنِنِي بِفَضْلِكَ عَمَّنْ سِوَاكَ',
    'رَبَّنَا آتِنَا فِي الدُّنْيَا حَسَنَةً وَفِي الْآخِرَةِ حَسَنَةً وَقِنَا عَذَابَ النَّارِ',
    'اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنَ الْهَمِّ وَالْحَزَنِ، وَالْعَجْزِ وَالْكَسَلِ',
    'اللَّهُمَّ اجْعَلْنِي مِنَ التَّوَّابِينَ وَاجْعَلْنِي مِنَ الْمُتَطَهِّرِينَ',
    'رَضِيتُ بِاللَّهِ رَبًّا وَبِالْإِسْلَامِ دِينًا وَبِمُحَمَّدٍ ﷺ نَبِيًّا',
    'سُبْحَانَ اللَّهِ، وَالْحَمْدُ لِلَّهِ، وَلَا إِلَهَ إِلَّا اللَّهُ، وَاللَّهُ أَكْبَرُ',
    'اللَّهُمَّ ارْزُقْنِي حُبَّكَ وَحُبَّ مَنْ يُحِبُّكَ وَالْعَمَلَ الَّذِي يُبَلِّغُنِي حُبَّكَ',
    'اللَّهُمَّ أَصْلِحْ لِي دِينِي الَّذِي هُوَ عِصْمَةُ أَمْرِي',
    'اللَّهُمَّ اجْعَلْ آخِرَ كَلَامِي مِنَ الدُّنْيَا لَا إِلَهَ إِلَّا اللَّهُ',
    'اللَّهُمَّ إِنِّي أَسْأَلُكَ رِضَاكَ وَالْجَنَّةَ وَأَعُوذُ بِكَ مِنْ سَخَطِكَ وَالنَّارِ',
    'وَمَنْ يَتَّقِ اللَّهَ يَجْعَلْ لَهُ مَخْرَجًا وَيَرْزُقْهُ مِنْ حَيْثُ لَا يَحْتَسِبُ',
    'أَلَا بِذِكْرِ اللَّهِ تَطْمَئِنُّ الْقُلُوبُ',
  ];

  /// Never throws: a failure here must not stop the app from starting.
  static Future<void> initialize() async {
    try {
      await _initialize();
      _ready = true;
    } on Object catch (error, stack) {
      debugPrint('notifications unavailable: $error\n$stack');
      _ready = false;
    }
  }

  static Future<void> _initialize() async {
    await _ensureTimeZone();

    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('res_app_icon'),
        // Permission is asked for later, from the in-app prompt, not on the
        // very first launch.
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
      onDidReceiveNotificationResponse: _onTap,
    );

    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (android != null) {
      await android.createNotificationChannel(
        AndroidNotificationChannel(
          athkarChannel,
          'تذكير بالأذكار',
          description: 'تذكير دوري بالأذكار والأدعية',
          importance: Importance.defaultImportance,
          ledColor: AppColors.light.gold,
          showBadge: false,
        ),
      );
      await android.createNotificationChannel(
        AndroidNotificationChannel(
          prayerChannel,
          'مواقيت الصلاة',
          description: 'تنبيه عند دخول وقت الصلاة',
          importance: Importance.high,
          ledColor: AppColors.light.gold,
          showBadge: false,
        ),
      );
    }
  }

  /// `zonedSchedule` needs a real IANA zone, otherwise every alarm lands at
  /// the wrong hour for anyone outside UTC.
  static Future<void> _ensureTimeZone() async {
    if (_timeZoneReady) return;
    tz_data.initializeTimeZones();
    try {
      final local = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(local.identifier));
    } on Object catch (error) {
      // An unknown zone must not take the whole app down; UTC still fires,
      // just less precisely.
      debugPrint('falling back to UTC for notifications: $error');
    }
    _timeZoneReady = true;
  }

  /// True when the OS will actually show what we post.
  static Future<bool> isAllowed() async {
    if (!_ready) return false;
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (android != null) {
      return await android.areNotificationsEnabled() ?? false;
    }

    final ios = _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    if (ios != null) {
      final settings = await ios.checkPermissions();
      return settings?.isEnabled ?? false;
    }
    return false;
  }

  /// Asks for permission only if it has not already been granted.
  static Future<bool> ensurePermission() async {
    if (!_ready) return false;
    if (await isAllowed()) return true;

    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (android != null) {
      return await android.requestNotificationsPermission() ?? false;
    }

    final ios = _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    if (ios != null) {
      return await ios.requestPermissions(alert: true, sound: true) ?? false;
    }
    return false;
  }

  /// Rebuilds the queue of dhikr reminders.
  ///
  /// Reminders are one-shot rather than repeating so each one can carry a
  /// different dhikr; the queue is topped back up every time the app opens.
  static Future<void> syncAthkarReminders({
    required bool enabled,
    required int intervalMinutes,
  }) async {
    if (!_ready) return;
    await _ensureTimeZone();
    await _cancelRange(_athkarIdBase, _athkarBatchSize);
    if (!enabled || intervalMinutes < 1) return;
    if (!await isAllowed()) return;

    final random = Random();
    var when = tz.TZDateTime.now(tz.local);
    var scheduled = 0;

    for (
      var attempt = 0;
      scheduled < _athkarBatchSize && attempt < _athkarBatchSize * 3;
      attempt++
    ) {
      when = when.add(Duration(minutes: intervalMinutes));
      if (_isQuietHour(when)) continue;

      final body = athkar[random.nextInt(athkar.length)];
      await _plugin.zonedSchedule(
        id: _athkarIdBase + scheduled,
        title: 'تذكير',
        body: body,
        scheduledDate: when,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            athkarChannel,
            'تذكير بالأذكار',
            channelDescription: 'تذكير دوري بالأذكار والأدعية',
            importance: Importance.defaultImportance,
            priority: Priority.defaultPriority,
            styleInformation: BigTextStyleInformation(body),
          ),
          iOS: const DarwinNotificationDetails(),
        ),
        // Inexact keeps us clear of the SCHEDULE_EXACT_ALARM permission and
        // the Play declaration that comes with it; a dhikr reminder does not
        // need to-the-second precision.
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
      scheduled++;
    }
  }

  /// Schedules a daily repeating alert at each of today's prayer times.
  static Future<void> syncPrayerReminders({
    required bool enabled,
    required List<PrayerSlot> schedule,
  }) async {
    if (!_ready) return;
    await _ensureTimeZone();
    await _cancelRange(_prayerIdBase, 8);
    if (!enabled) return;
    if (!await isAllowed()) return;

    var id = _prayerIdBase;
    for (final slot in schedule.where((s) => s.isPrayer)) {
      await _plugin.zonedSchedule(
        id: id++,
        title: 'حان الآن وقت ${slot.label}',
        body: 'اللهم اجعلنا من المحافظين على الصلاة',
        scheduledDate: _nextOccurrenceOf(slot.time),
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            prayerChannel,
            'مواقيت الصلاة',
            channelDescription: 'تنبيه عند دخول وقت الصلاة',
            importance: Importance.high,
            priority: Priority.high,
            category: AndroidNotificationCategory.reminder,
          ),
          iOS: const DarwinNotificationDetails(),
        ),
        // A prayer alert is worthless if the OS batches it ten minutes late,
        // so this is the one place that spends an exact alarm.
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        // Repeats daily at the same clock time. Prayer times drift by a
        // minute or two a day, and every app launch re-syncs them.
        matchDateTimeComponents: DateTimeComponents.time,
      );
    }
  }

  static tz.TZDateTime _nextOccurrenceOf(DateTime time) {
    final now = tz.TZDateTime.now(tz.local);
    var next = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      time.hour,
      time.minute,
    );
    if (!next.isAfter(now)) next = next.add(const Duration(days: 1));
    return next;
  }

  /// Cancels only the ids the OS is actually holding.
  ///
  /// Blindly cancelling a whole id range floods NotificationManager, which
  /// rate-limits to about five operations a second and sheds the rest —
  /// visible in logcat as "Shedding cancel (dupe) … rate limit exceeded".
  static Future<void> _cancelRange(int base, int count) async {
    final pending = await _plugin.pendingNotificationRequests();
    final live = pending
        .map((n) => n.id)
        .where((id) => id >= base && id < base + count);
    for (final id in live) {
      await _plugin.cancel(id: id);
    }
  }

  static Future<void> cancelAll() => _plugin.cancelAll();

  /// Exposed for tests: what the OS is currently holding for us.
  static Future<List<PendingNotificationRequest>> pending() =>
      _plugin.pendingNotificationRequests();

  static bool _isQuietHour(DateTime time) {
    final hour = time.hour;
    return hour >= _quietFromHour || hour < _quietToHour;
  }

  @pragma('vm:entry-point')
  static void _onTap(NotificationResponse response) {
    // Tapping a reminder simply brings the app forward; nothing to do here.
  }
}
