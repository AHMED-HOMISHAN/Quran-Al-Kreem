import 'package:quran/quran.dart' as quran;

/// One verse matching a search, with the span that matched.
class SearchHit {
  const SearchHit({
    required this.surah,
    required this.verse,
    required this.text,
    required this.matchStart,
    required this.matchEnd,
  });

  final int surah;
  final int verse;

  /// The original, fully vocalised verse text.
  final String text;

  /// Range within [text] to highlight.
  final int matchStart;
  final int matchEnd;

  String get surahName => quran.getSurahNameArabic(surah);
}

/// Diacritic-insensitive search over the whole mushaf.
///
/// The `quran` package only offers a literal `contains` over the vocalised
/// text, which is why the old screen had to warn users to type the harakat
/// exactly. This builds a folded index once and maps matches back onto the
/// original characters, so "الرحمن" finds "ٱلرَّحْمَٰنِ" — and the result can
/// still be highlighted in place.
class QuranSearchRepository {
  QuranSearchRepository._();

  static final QuranSearchRepository instance = QuranSearchRepository._();

  List<_IndexedVerse>? _index;
  Future<List<_IndexedVerse>>? _building;

  Future<List<_IndexedVerse>> _ensureIndex() {
    if (_index != null) return Future.value(_index);
    return _building ??= Future(() {
      final entries = <_IndexedVerse>[];
      for (var surah = 1; surah <= quran.totalSurahCount; surah++) {
        final verseCount = quran.getVerseCount(surah);
        for (var verse = 1; verse <= verseCount; verse++) {
          final text = quran.getVerse(surah, verse, verseEndSymbol: false);
          final folded = _fold(text);
          entries.add(
            _IndexedVerse(
              surah: surah,
              verse: verse,
              text: text,
              folded: folded.text,
              offsets: folded.offsets,
            ),
          );
        }
      }
      _index = entries;
      _building = null;
      return entries;
    });
  }

  /// Warms the index so the first query does not pay for building it.
  void warmUp() => _ensureIndex();

  Future<List<SearchHit>> search(String query, {int limit = 400}) async {
    final needle = _fold(query).text;
    if (needle.isEmpty) return const [];

    final index = await _ensureIndex();
    final hits = <SearchHit>[];
    for (final entry in index) {
      final at = entry.folded.indexOf(needle);
      if (at < 0) continue;
      hits.add(
        SearchHit(
          surah: entry.surah,
          verse: entry.verse,
          text: entry.text,
          matchStart: entry.offsets[at],
          // The end offset is the character *after* the last matched one.
          matchEnd: at + needle.length < entry.offsets.length
              ? entry.offsets[at + needle.length]
              : entry.text.length,
        ),
      );
      if (hits.length >= limit) break;
    }
    return hits;
  }

  /// Total matches, which can exceed the truncated result list.
  Future<int> countMatches(String query) async {
    final needle = _fold(query).text;
    if (needle.isEmpty) return 0;
    final index = await _ensureIndex();
    return index.where((e) => e.folded.contains(needle)).length;
  }
}

class _IndexedVerse {
  const _IndexedVerse({
    required this.surah,
    required this.verse,
    required this.text,
    required this.folded,
    required this.offsets,
  });

  final int surah;
  final int verse;
  final String text;
  final String folded;

  /// `offsets[i]` is the index in [text] that produced `folded[i]`.
  final List<int> offsets;
}

/// Harakat, tatweel and the quranic annotation marks — all dropped when
/// folding, since users never type them into a search box.
const String _stripped =
    'ـ' // ـ tatweel
    'ؘؙؚؐؑؒؓؔؕؖؗ'
    'ًٌٍَُِّْٕٓٔ'
    'ٰٖٜٟٗ٘ٙٚٛٝٞ'
    'ۖۗۘۙۚۛۜ۝۞۟'
    'ۣ۠ۡۢۤۥۦۧۨ۩'
    '۪ۭ۫۬';

({String text, List<int> offsets}) _fold(String input) {
  final buffer = StringBuffer();
  final offsets = <int>[];

  for (var i = 0; i < input.length; i++) {
    final ch = input[i];
    if (_stripped.contains(ch)) continue;

    final folded = switch (ch) {
      'أ' || 'إ' || 'آ' || 'ٱ' || 'ا' => 'ا',
      'ى' || 'ي' => 'ي',
      'ة' || 'ه' => 'ه',
      'ؤ' => 'و',
      'ئ' => 'ي',
      _ => ch,
    };

    if (folded == ' ' && buffer.isEmpty) continue;
    buffer.write(folded);
    offsets.add(i);
  }

  return (text: buffer.toString().trim(), offsets: offsets);
}
