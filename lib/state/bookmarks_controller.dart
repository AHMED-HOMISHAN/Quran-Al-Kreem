import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:quran/quran.dart' as quran;

import '../core/storage/prefs.dart';

/// A saved verse.
@immutable
class Bookmark {
  const Bookmark({
    required this.surah,
    required this.verse,
    required this.savedAt,
  });

  factory Bookmark.fromMap(Map<String, dynamic> map) => Bookmark(
    surah: map['s'] as int,
    verse: map['v'] as int,
    savedAt: DateTime.fromMillisecondsSinceEpoch(map['t'] as int? ?? 0),
  );

  final int surah;
  final int verse;
  final DateTime savedAt;

  String get surahName => quran.getSurahNameArabic(surah);

  String get reference => 'سورة $surahName • الآية $verse';

  Map<String, dynamic> toMap() => {
    's': surah,
    'v': verse,
    't': savedAt.millisecondsSinceEpoch,
  };

  @override
  bool operator ==(Object other) =>
      other is Bookmark && other.surah == surah && other.verse == verse;

  @override
  int get hashCode => Object.hash(surah, verse);
}

/// Saved verses plus the single "continue reading" position.
///
/// The previous build could only remember one verse — this keeps an unlimited
/// list and tracks the reading position separately, so bookmarking a verse no
/// longer overwrites where you left off.
class BookmarksController extends ChangeNotifier {
  BookmarksController() {
    _bookmarks = Prefs.getStringList(PrefKeys.bookmarks)
        .map((raw) {
          try {
            return Bookmark.fromMap(json.decode(raw) as Map<String, dynamic>);
          } on Object {
            return null;
          }
        })
        .whereType<Bookmark>()
        .toList();

    final last = Prefs.getJson(PrefKeys.lastRead);
    if (last != null) {
      _lastReadSurah = last['s'] as int?;
      _lastReadVerse = last['v'] as int?;
    }
  }

  late List<Bookmark> _bookmarks;
  int? _lastReadSurah;
  int? _lastReadVerse;

  /// Newest first.
  List<Bookmark> get bookmarks =>
      List.unmodifiable(_bookmarks.reversed.toList());

  int get count => _bookmarks.length;

  int? get lastReadSurah => _lastReadSurah;
  int? get lastReadVerse => _lastReadVerse;
  bool get hasLastRead => _lastReadSurah != null;

  bool isBookmarked(int surah, int verse) => _bookmarks.contains(
    Bookmark(surah: surah, verse: verse, savedAt: _epoch),
  );

  static final DateTime _epoch = DateTime.fromMillisecondsSinceEpoch(0);

  /// Adds or removes the verse. Returns `true` when it is now bookmarked.
  bool toggle(int surah, int verse) {
    final existing = Bookmark(surah: surah, verse: verse, savedAt: _epoch);
    final wasBookmarked = _bookmarks.remove(existing);
    if (!wasBookmarked) {
      _bookmarks.add(
        Bookmark(surah: surah, verse: verse, savedAt: DateTime.now()),
      );
    }
    _persist();
    notifyListeners();
    return !wasBookmarked;
  }

  void remove(Bookmark bookmark) {
    _bookmarks.remove(bookmark);
    _persist();
    notifyListeners();
  }

  void clearAll() {
    _bookmarks.clear();
    _persist();
    notifyListeners();
  }

  /// Records where the reader currently is. Called as the user scrolls, so it
  /// writes only when the verse actually changes.
  void setLastRead(int surah, int verse) {
    if (_lastReadSurah == surah && _lastReadVerse == verse) return;
    _lastReadSurah = surah;
    _lastReadVerse = verse;
    Prefs.setJson(PrefKeys.lastRead, {'s': surah, 'v': verse});
    notifyListeners();
  }

  void _persist() {
    Prefs.setStringList(
      PrefKeys.bookmarks,
      _bookmarks.map((b) => json.encode(b.toMap())).toList(),
    );
  }
}
