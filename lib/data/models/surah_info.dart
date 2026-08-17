import 'package:quran/quran.dart' as quran;

/// Metadata for one surah, derived from the bundled `quran` package rather
/// than a JSON asset — no I/O, no parsing, always consistent with the text.
class SurahInfo {
  SurahInfo(this.number)
    : name = quran.getSurahNameArabic(number),
      latinName = quran.getSurahName(number),
      verseCount = quran.getVerseCount(number),
      pages = quran.getSurahPages(number),
      isMakki = quran.getPlaceOfRevelation(number) == 'Makkah';

  final int number;
  final String name;
  final String latinName;
  final int verseCount;
  final List<int> pages;
  final bool isMakki;

  int get firstPage => pages.isEmpty ? 1 : pages.first;

  int get juz => quran.getJuzNumber(number, 1);

  String get revelationLabel => isMakki ? 'مكية' : 'مدنية';

  /// Every surah opens with the basmala except At-Tawbah, and Al-Fatihah
  /// counts it as its own first verse.
  bool get showsBasmala => number != 1 && number != 9;

  static final List<SurahInfo> all = List.unmodifiable(
    List.generate(quran.totalSurahCount, (i) => SurahInfo(i + 1)),
  );

  static SurahInfo of(int number) => all[number - 1];
}
