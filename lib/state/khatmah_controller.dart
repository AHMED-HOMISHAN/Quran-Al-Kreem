import 'package:flutter/foundation.dart';
import 'package:quran/quran.dart' as quran;

import '../core/storage/prefs.dart';
import '../core/utils/arabic.dart';

/// Tracks a Qur'an completion plan (ختمة) and the reading streak.
///
/// The plan is expressed as "finish in N days"; everything else — pages per
/// day, whether you are ahead or behind, the projected finish date — is
/// derived from that plus the furthest page reached.
class KhatmahController extends ChangeNotifier {
  KhatmahController() {
    final start = Prefs.getString(PrefKeys.khatmahStart);
    _startedOn = start == null ? null : DateTime.tryParse(start);
    _targetDays = Prefs.getInt(PrefKeys.khatmahTargetDays) ?? 30;
    _page = Prefs.getInt(PrefKeys.khatmahPage) ?? 0;
    _readDays = Prefs.getStringList(PrefKeys.readDays).toList();
  }

  static const int totalPages = quran.totalPagesCount;

  DateTime? _startedOn;
  late int _targetDays;
  late int _page;
  late List<String> _readDays;

  bool get isActive => _startedOn != null;
  DateTime? get startedOn => _startedOn;
  int get targetDays => _targetDays;

  /// Furthest page completed, 0 when nothing has been read yet.
  int get page => _page;

  double get progress => (_page / totalPages).clamp(0.0, 1.0);

  int get pagesRemaining => (totalPages - _page).clamp(0, totalPages);

  int get pagesPerDay => (totalPages / _targetDays).ceil();

  /// Days elapsed since the plan started, counting the first day as day 1.
  int get dayNumber {
    if (_startedOn == null) return 0;
    return DateTime.now().difference(_dateOnly(_startedOn!)).inDays + 1;
  }

  /// Where the plan says you should be by the end of today.
  int get expectedPage => (pagesPerDay * dayNumber).clamp(0, totalPages);

  /// Positive when ahead of schedule, negative when behind.
  int get pagesAhead => _page - expectedPage;

  DateTime? get projectedFinish {
    if (_startedOn == null) return null;
    return _dateOnly(_startedOn!).add(Duration(days: _targetDays));
  }

  /// Consecutive days ending today (or yesterday) with recorded reading.
  int get streak {
    if (_readDays.isEmpty) return 0;
    final days = _readDays.toSet();
    var cursor = _dateOnly(DateTime.now());
    // A streak survives until the end of the following day.
    if (!days.contains(Ar.isoDay(cursor))) {
      cursor = cursor.subtract(const Duration(days: 1));
      if (!days.contains(Ar.isoDay(cursor))) return 0;
    }
    var count = 0;
    while (days.contains(Ar.isoDay(cursor))) {
      count++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return count;
  }

  bool get readToday => _readDays.contains(Ar.isoDay(DateTime.now()));

  /// Days read in the last [span] days, oldest first — drives the streak grid.
  List<bool> recentDays({int span = 14}) {
    final days = _readDays.toSet();
    final today = _dateOnly(DateTime.now());
    return List.generate(span, (i) {
      final date = today.subtract(Duration(days: span - 1 - i));
      return days.contains(Ar.isoDay(date));
    });
  }

  void start({int targetDays = 30}) {
    _startedOn = _dateOnly(DateTime.now());
    _targetDays = targetDays;
    _page = 0;
    Prefs.setString(PrefKeys.khatmahStart, _startedOn!.toIso8601String());
    Prefs.setInt(PrefKeys.khatmahTargetDays, targetDays);
    Prefs.setInt(PrefKeys.khatmahPage, 0);
    notifyListeners();
  }

  void setTargetDays(int days) {
    if (_targetDays == days) return;
    _targetDays = days;
    Prefs.setInt(PrefKeys.khatmahTargetDays, days);
    notifyListeners();
  }

  void cancel() {
    _startedOn = null;
    _page = 0;
    Prefs.remove(PrefKeys.khatmahStart);
    Prefs.remove(PrefKeys.khatmahPage);
    notifyListeners();
  }

  /// Called by the reader as pages are turned. Only ever moves forward, so
  /// re-reading an earlier surah does not reset the plan.
  void recordPage(int pageNumber) {
    markReadToday();
    if (pageNumber <= _page) return;
    _page = pageNumber.clamp(0, totalPages);
    Prefs.setInt(PrefKeys.khatmahPage, _page);
    notifyListeners();
  }

  /// Lets the user correct the plan by hand from the khatmah screen.
  void setPage(int pageNumber) {
    _page = pageNumber.clamp(0, totalPages);
    Prefs.setInt(PrefKeys.khatmahPage, _page);
    notifyListeners();
  }

  void markReadToday() {
    final today = Ar.isoDay(DateTime.now());
    if (_readDays.contains(today)) return;
    _readDays.add(today);
    // A year of history is plenty for the streak and the activity grid.
    if (_readDays.length > 366) {
      _readDays = _readDays.sublist(_readDays.length - 366);
    }
    Prefs.setStringList(PrefKeys.readDays, _readDays);
    notifyListeners();
  }

  static DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);
}
