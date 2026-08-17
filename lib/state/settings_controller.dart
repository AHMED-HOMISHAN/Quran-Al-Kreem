import 'package:flutter/material.dart';

import '../core/storage/prefs.dart';
import '../core/theme/app_typography.dart';
import '../data/static/cities.dart';

/// App-wide preferences.
///
/// Replaces the old set of mutable top-level `Color` globals: the theme is now
/// driven by [themeMode] through `MaterialApp`, so every widget rebuilds
/// correctly and nothing leaks between screens.
class SettingsController extends ChangeNotifier {
  SettingsController() {
    _themeMode = _readThemeMode();
    _quranFontSize = Prefs.getDouble(PrefKeys.quranFontSize) ?? 26;
    _quranFont = QuranFont.values.firstWhere(
      (f) => f.name == Prefs.getString(PrefKeys.quranFont),
      orElse: () => QuranFont.uthmani,
    );
    _cityId = Prefs.getString(PrefKeys.cityId);
    _hanafiAsr = Prefs.getBool(PrefKeys.madhabHanafi) ?? false;
    _notificationsEnabled =
        Prefs.getBool(PrefKeys.notificationsEnabled) ?? true;
    _notificationInterval =
        Prefs.getInt(PrefKeys.notificationIntervalMinutes) ?? 30;
    _keepScreenOn = Prefs.getBool(PrefKeys.keepScreenOn) ?? false;
    _hijriOffset = Prefs.getInt(PrefKeys.hijriOffset) ?? 0;
  }

  static const double minFontSize = 18;
  static const double maxFontSize = 44;

  late ThemeMode _themeMode;
  late double _quranFontSize;
  late QuranFont _quranFont;
  late String? _cityId;
  late bool _hanafiAsr;
  late bool _notificationsEnabled;
  late int _notificationInterval;
  late bool _notificationPromptDismissed =
      Prefs.getBool(PrefKeys.notificationPromptDismissed) ?? false;
  late bool _keepScreenOn;
  late int _hijriOffset;

  ThemeMode get themeMode => _themeMode;
  double get quranFontSize => _quranFontSize;
  QuranFont get quranFont => _quranFont;
  City get city => City.byId(_cityId);
  bool get hanafiAsr => _hanafiAsr;
  bool get notificationsEnabled => _notificationsEnabled;
  int get notificationInterval => _notificationInterval;

  /// True once the user has acted on the in-app reminder offer, either by
  /// accepting it or by waving it away.
  bool get notificationPromptDismissed => _notificationPromptDismissed;

  void dismissNotificationPrompt() {
    if (_notificationPromptDismissed) return;
    _notificationPromptDismissed = true;
    Prefs.setBool(PrefKeys.notificationPromptDismissed, true);
    notifyListeners();
  }

  bool get keepScreenOn => _keepScreenOn;

  /// Days to shift the arithmetic Hijri calendar by, so the displayed date
  /// matches the local moon sighting. Clamped to a sensible range.
  int get hijriOffset => _hijriOffset;

  static const int maxHijriOffset = 2;

  void setHijriOffset(int days) {
    final clamped = days.clamp(-maxHijriOffset, maxHijriOffset);
    if (_hijriOffset == clamped) return;
    _hijriOffset = clamped;
    Prefs.setInt(PrefKeys.hijriOffset, clamped);
    notifyListeners();
  }

  /// True once the user has explicitly chosen a city, so onboarding prompts
  /// can stop nagging.
  bool get hasChosenCity => _cityId != null;

  ThemeMode _readThemeMode() {
    return switch (Prefs.getString(PrefKeys.themeMode)) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  void setThemeMode(ThemeMode mode) {
    if (_themeMode == mode) return;
    _themeMode = mode;
    Prefs.setString(PrefKeys.themeMode, mode.name);
    notifyListeners();
  }

  /// Cycles system → light → dark, for the one-tap header button.
  void cycleThemeMode() {
    setThemeMode(switch (_themeMode) {
      ThemeMode.system => ThemeMode.light,
      ThemeMode.light => ThemeMode.dark,
      ThemeMode.dark => ThemeMode.system,
    });
  }

  void setQuranFontSize(double size) {
    final clamped = size.clamp(minFontSize, maxFontSize).toDouble();
    if (_quranFontSize == clamped) return;
    _quranFontSize = clamped;
    Prefs.setDouble(PrefKeys.quranFontSize, clamped);
    notifyListeners();
  }

  void setQuranFont(QuranFont font) {
    if (_quranFont == font) return;
    _quranFont = font;
    Prefs.setString(PrefKeys.quranFont, font.name);
    notifyListeners();
  }

  void setCity(City city) {
    if (_cityId == city.id) return;
    _cityId = city.id;
    Prefs.setString(PrefKeys.cityId, city.id);
    notifyListeners();
  }

  void setHanafiAsr(bool value) {
    if (_hanafiAsr == value) return;
    _hanafiAsr = value;
    Prefs.setBool(PrefKeys.madhabHanafi, value);
    notifyListeners();
  }

  void setNotificationsEnabled(bool value) {
    if (_notificationsEnabled == value) return;
    _notificationsEnabled = value;
    Prefs.setBool(PrefKeys.notificationsEnabled, value);
    notifyListeners();
  }

  void setNotificationInterval(int minutes) {
    if (_notificationInterval == minutes) return;
    _notificationInterval = minutes;
    Prefs.setInt(PrefKeys.notificationIntervalMinutes, minutes);
    notifyListeners();
  }

  void setKeepScreenOn(bool value) {
    if (_keepScreenOn == value) return;
    _keepScreenOn = value;
    Prefs.setBool(PrefKeys.keepScreenOn, value);
    notifyListeners();
  }
}
