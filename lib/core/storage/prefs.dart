import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Thin synchronous facade over [SharedPreferences].
///
/// [init] is awaited once during startup, after which every controller can
/// read and write settings without `async` plumbing in the widget layer.
abstract final class Prefs {
  // Not `final`: tests re-initialise between cases.
  static late SharedPreferences _prefs;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  static String? getString(String key) => _prefs.getString(key);
  static int? getInt(String key) => _prefs.getInt(key);
  static double? getDouble(String key) => _prefs.getDouble(key);
  static bool? getBool(String key) => _prefs.getBool(key);
  static List<String> getStringList(String key) =>
      _prefs.getStringList(key) ?? const [];

  static Future<void> setString(String key, String value) =>
      _prefs.setString(key, value);
  static Future<void> setInt(String key, int value) =>
      _prefs.setInt(key, value);
  static Future<void> setDouble(String key, double value) =>
      _prefs.setDouble(key, value);
  static Future<void> setBool(String key, bool value) =>
      _prefs.setBool(key, value);
  static Future<void> setStringList(String key, List<String> value) =>
      _prefs.setStringList(key, value);
  static Future<void> remove(String key) => _prefs.remove(key);

  /// Reads a JSON object, returning `null` when absent or corrupt.
  static Map<String, dynamic>? getJson(String key) {
    final raw = _prefs.getString(key);
    if (raw == null) return null;
    try {
      final decoded = json.decode(raw);
      return decoded is Map<String, dynamic> ? decoded : null;
    } on FormatException {
      return null;
    }
  }

  static Future<void> setJson(String key, Map<String, dynamic> value) =>
      _prefs.setString(key, json.encode(value));
}

/// Every persisted key in one place, so nothing is stringly-typed twice.
abstract final class PrefKeys {
  static const themeMode = 'settings.themeMode';
  static const quranFontSize = 'settings.quranFontSize';
  static const quranFont = 'settings.quranFont';
  static const showTafseerHint = 'settings.showTafseerHint';
  static const keepScreenOn = 'settings.keepScreenOn';
  static const cityId = 'settings.cityId';
  static const madhabHanafi = 'settings.madhabHanafi';
  static const hijriOffset = 'settings.hijriOffset';

  static const notificationsEnabled = 'notifications.enabled';
  static const notificationIntervalMinutes = 'notifications.intervalMinutes';
  static const notificationPromptDismissed = 'notifications.promptDismissed';

  static const bookmarks = 'quran.bookmarks';
  static const lastRead = 'quran.lastRead';

  static const khatmahStart = 'khatmah.start';
  static const khatmahTargetDays = 'khatmah.targetDays';
  static const khatmahPage = 'khatmah.page';
  static const readDays = 'khatmah.readDays';

  static const tasbihCount = 'tasbih.count';
  static const tasbihTarget = 'tasbih.target';
  static const tasbihPreset = 'tasbih.preset';
  static const tasbihLifetime = 'tasbih.lifetime';
  static const tasbihHaptics = 'tasbih.haptics';
}
