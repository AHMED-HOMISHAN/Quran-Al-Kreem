import 'dart:async';

import 'package:adhan/adhan.dart';
import 'package:flutter/material.dart';

import '../data/static/cities.dart';

/// One row in the daily timetable.
@immutable
class PrayerSlot {
  const PrayerSlot({
    required this.prayer,
    required this.label,
    required this.icon,
    required this.time,
  });

  final Prayer prayer;
  final String label;
  final IconData icon;
  final DateTime time;

  /// Sunrise is shown in the timetable but is not a prayer.
  bool get isPrayer => prayer != Prayer.sunrise;
}

/// Computes prayer times for the selected city, entirely offline.
///
/// Deliberately does not tick every second: the widget showing the countdown
/// owns its own ticker, so a 1 Hz rebuild does not propagate through the app.
/// This controller only re-checks every half minute whether the *next prayer*
/// (or the calendar day) has changed.
class PrayerController extends ChangeNotifier {
  PrayerController(this._city, this._hanafiAsr) {
    _recompute();
    _timer = Timer.periodic(const Duration(seconds: 30), (_) => _refresh());
  }

  City _city;
  bool _hanafiAsr;
  Timer? _timer;

  late PrayerTimes _times;
  late DateTime _computedFor;
  late List<PrayerSlot> _schedule;
  late Prayer _next;
  late DateTime _nextTime;

  City get city => _city;
  PrayerTimes get times => _times;
  List<PrayerSlot> get schedule => _schedule;

  /// The upcoming prayer — rolls over to tomorrow's Fajr after Isha.
  Prayer get nextPrayer => _next;
  DateTime get nextPrayerTime => _nextTime;
  String get nextPrayerLabel => labelOf(_next);

  Duration get untilNext {
    final diff = _nextTime.difference(DateTime.now());
    return diff.isNegative ? Duration.zero : diff;
  }

  /// The prayer whose window we are currently inside, for highlighting.
  Prayer get currentPrayer => _times.currentPrayer();

  SunnahTimes get sunnah => SunnahTimes(_times);

  /// Fraction of the way from the previous prayer to the next one.
  double get windowProgress {
    final previous = _previousTime();
    final span = _nextTime.difference(previous).inSeconds;
    if (span <= 0) return 0;
    final done = DateTime.now().difference(previous).inSeconds;
    return (done / span).clamp(0.0, 1.0);
  }

  void update(City city, bool hanafiAsr) {
    if (_city.id == city.id && _hanafiAsr == hanafiAsr) return;
    _city = city;
    _hanafiAsr = hanafiAsr;
    _recompute();
    notifyListeners();
  }

  CalculationParameters get _params {
    final params = _city.method.getParameters();
    params.madhab = _hanafiAsr ? Madhab.hanafi : Madhab.shafi;
    return params;
  }

  void _recompute() {
    final now = DateTime.now();
    _computedFor = DateTime(now.year, now.month, now.day);
    _times = PrayerTimes.today(_city.coordinates, _params);
    _schedule = [
      PrayerSlot(
        prayer: Prayer.fajr,
        label: 'الفجر',
        icon: Icons.dark_mode_outlined,
        time: _times.fajr,
      ),
      PrayerSlot(
        prayer: Prayer.sunrise,
        label: 'الشروق',
        icon: Icons.wb_twilight_rounded,
        time: _times.sunrise,
      ),
      PrayerSlot(
        prayer: Prayer.dhuhr,
        label: 'الظهر',
        icon: Icons.light_mode_rounded,
        time: _times.dhuhr,
      ),
      PrayerSlot(
        prayer: Prayer.asr,
        label: 'العصر',
        icon: Icons.wb_sunny_outlined,
        time: _times.asr,
      ),
      PrayerSlot(
        prayer: Prayer.maghrib,
        label: 'المغرب',
        icon: Icons.wb_twilight_outlined,
        time: _times.maghrib,
      ),
      PrayerSlot(
        prayer: Prayer.isha,
        label: 'العشاء',
        icon: Icons.nightlight_round,
        time: _times.isha,
      ),
    ];
    _resolveNext();
  }

  void _resolveNext() {
    final next = _times.nextPrayer();
    if (next == Prayer.none) {
      // Past Isha — the next prayer is tomorrow's Fajr.
      final tomorrow = DateTime.now().add(const Duration(days: 1));
      final tomorrowTimes = PrayerTimes(
        _city.coordinates,
        DateComponents.from(tomorrow),
        _params,
      );
      _next = Prayer.fajr;
      _nextTime = tomorrowTimes.fajr;
      return;
    }
    _next = next;
    _nextTime = _times.timeForPrayer(next) ?? _times.fajr;
  }

  DateTime _previousTime() {
    final current = _times.currentPrayer();
    if (current == Prayer.none) {
      // Before today's Fajr: measure from yesterday's Isha.
      final yesterday = DateTime.now().subtract(const Duration(days: 1));
      return PrayerTimes(
        _city.coordinates,
        DateComponents.from(yesterday),
        _params,
      ).isha;
    }
    return _times.timeForPrayer(current) ?? _times.fajr;
  }

  void _refresh() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    if (today != _computedFor) {
      _recompute();
      notifyListeners();
      return;
    }
    final previousNext = _next;
    _resolveNext();
    if (previousNext != _next) notifyListeners();
  }

  static String labelOf(Prayer prayer) => switch (prayer) {
    Prayer.fajr => 'الفجر',
    Prayer.sunrise => 'الشروق',
    Prayer.dhuhr => 'الظهر',
    Prayer.asr => 'العصر',
    Prayer.maghrib => 'المغرب',
    Prayer.isha => 'العشاء',
    Prayer.none => '—',
  };

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
