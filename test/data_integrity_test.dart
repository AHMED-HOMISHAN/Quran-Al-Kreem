import 'package:adhan/adhan.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:islamic/data/repositories/azkar_repository.dart';
import 'package:islamic/data/repositories/quran_search_repository.dart';
import 'package:islamic/data/repositories/tafseer_repository.dart';
import 'package:islamic/data/static/cities.dart';
import 'package:islamic/data/static/daily_verses.dart';
import 'package:islamic/data/models/azkar.dart';
import 'package:quran/quran.dart' as quran;

/// Checks the bundled data actually lines up with the mushaf, rather than
/// trusting that it does. A gap here shows up in the app as an empty tafsir
/// pane or a verse that cannot be opened.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('tafsir asset', () {
    test('covers every verse of every surah', () async {
      final missing = <String>[];
      for (var surah = 1; surah <= quran.totalSurahCount; surah++) {
        final verseCount = quran.getVerseCount(surah);
        for (var verse = 1; verse <= verseCount; verse++) {
          final text = await TafseerRepository.instance.verse(surah, verse);
          if (text == null) missing.add('$surah:$verse');
        }
      }
      expect(
        missing,
        isEmpty,
        reason:
            'verses without tafsir: ${missing.take(20).join(', ')} '
            '(${missing.length} total)',
      );
    });
  });

  group('azkar asset', () {
    test('every declared category resolves to a non-empty list', () async {
      for (final category in AzkarCategory.all) {
        final items = await AzkarRepository.instance.category(category.key);
        expect(items, isNotEmpty, reason: 'empty category: ${category.key}');
        for (final dhikr in items) {
          expect(
            dhikr.repeat,
            greaterThan(0),
            reason: 'bad repeat count in ${category.key}',
          );
        }
      }
    });
  });

  group('verse of the day', () {
    test('every curated reference exists in the mushaf', () {
      for (final pick in kDailyVerses) {
        expect(pick.surah, inInclusiveRange(1, quran.totalSurahCount));
        expect(
          pick.verse,
          inInclusiveRange(1, quran.getVerseCount(pick.surah)),
          reason: 'out of range: ${pick.surah}:${pick.verse}',
        );
      }
    });

    test('rotates across the year and repeats deterministically', () {
      final picks = <String>{};
      for (var day = 0; day < 60; day++) {
        final date = DateTime(2026, 1, 1).add(Duration(days: day));
        final pick = verseOfTheDay(date);
        picks.add('${pick.surah}:${pick.verse}');
        expect(verseOfTheDay(date), pick);
      }
      expect(picks.length, greaterThan(30));
    });
  });

  group('search', () {
    test('finds a verse typed without any harakat', () async {
      final hits = await QuranSearchRepository.instance.search('الرحمن الرحيم');
      expect(hits, isNotEmpty);
      // Al-Fatihah 1:3 is the plainest instance.
      expect(hits.any((h) => h.surah == 1 && h.verse == 3), isTrue);
    });

    test('highlight range lands on real characters of the verse', () async {
      final hits = await QuranSearchRepository.instance.search('الحمد');
      expect(hits, isNotEmpty);
      for (final hit in hits.take(50)) {
        expect(hit.matchStart, greaterThanOrEqualTo(0));
        expect(hit.matchEnd, greaterThan(hit.matchStart));
        expect(hit.matchEnd, lessThanOrEqualTo(hit.text.length));
      }
    });
  });

  group('prayer times', () {
    // Cross-checked against the Umm al-Qura published timetable for
    // Makkah on 15 August 2026.
    test('Makkah times land within a minute of the published timetable', () {
      final params = CalculationMethod.umm_al_qura.getParameters()
        ..madhab = Madhab.shafi;
      final times = PrayerTimes(
        City.makkah.coordinates,
        DateComponents(2026, 8, 15),
        params,
      );

      void near(DateTime actual, int hour, int minute) {
        final expected = DateTime(2026, 8, 15, hour, minute);
        final drift = actual.difference(expected).inMinutes.abs();
        expect(
          drift,
          lessThanOrEqualTo(1),
          reason: 'expected ~$hour:$minute, got $actual',
        );
      }

      near(times.fajr, 4, 38);
      near(times.sunrise, 5, 59);
      near(times.dhuhr, 12, 25);
      near(times.asr, 15, 47);
      near(times.maghrib, 18, 51);
      near(times.isha, 20, 21);
    });

    test('every bundled city produces an ordered timetable', () {
      for (final city in City.all) {
        final times = PrayerTimes(
          city.coordinates,
          DateComponents(2026, 8, 15),
          city.method.getParameters(),
        );
        final ordered = [
          times.fajr,
          times.sunrise,
          times.dhuhr,
          times.asr,
          times.maghrib,
          times.isha,
        ];
        for (var i = 1; i < ordered.length; i++) {
          expect(
            ordered[i].isAfter(ordered[i - 1]),
            isTrue,
            reason: '${city.label}: prayer $i is out of order',
          );
        }
      }
    });

    test('hanafi asr falls after shafi asr', () {
      final coords = City.makkah.coordinates;
      final date = DateComponents(2026, 8, 15);
      final shafi = PrayerTimes(
        coords,
        date,
        CalculationMethod.umm_al_qura.getParameters()..madhab = Madhab.shafi,
      );
      final hanafi = PrayerTimes(
        coords,
        date,
        CalculationMethod.umm_al_qura.getParameters()..madhab = Madhab.hanafi,
      );
      expect(hanafi.asr.isAfter(shafi.asr), isTrue);
    });
  });

  group('qibla', () {
    test('known bearings match published values within a degree', () {
      // Initial great-circle bearings to the Kaaba, computed independently of
      // the adhan package with the standard forward-azimuth formula.
      final expected = <String, double>{
        'صنعاء': 326.3,
        'الرياض': 243.8,
        'القاهرة': 136.1,
        'إسطنبول': 151.6,
        'جاكرتا': 295.2,
        'لندن': 119.0,
        'نيويورك': 58.5,
        'الدار البيضاء': 93.7,
      };

      for (final entry in expected.entries) {
        final city = City.all.firstWhere((c) => c.name == entry.key);
        final bearing = Qibla(city.coordinates).direction;
        expect(
          (bearing - entry.value).abs(),
          lessThan(1.0),
          reason:
              '${city.name}: expected ~${entry.value}°, got '
              '${bearing.toStringAsFixed(1)}°',
        );
      }
    });

    test('every city yields a bearing in range', () {
      for (final city in City.all) {
        final bearing = Qibla(city.coordinates).direction;
        expect(bearing, inInclusiveRange(0, 360), reason: city.label);
      }
    });
  });
}
