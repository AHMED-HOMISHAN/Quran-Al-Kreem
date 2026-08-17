import 'package:hijri/hijri_calendar.dart';
import 'package:intl/intl.dart' as intl;

/// Arabic-language formatting helpers.
///
/// The app is Arabic-only, so rather than pulling a locale package for a
/// handful of strings these are kept explicit and readable.
abstract final class Ar {
  static const List<String> hijriMonths = [
    'مُحَرَّم',
    'صَفَر',
    'ربيع الأول',
    'ربيع الآخر',
    'جمادى الأولى',
    'جمادى الآخرة',
    'رجب',
    'شعبان',
    'رمضان',
    'شوّال',
    'ذو القعدة',
    'ذو الحجة',
  ];

  static const List<String> weekdays = [
    'الاثنين', // DateTime.monday == 1
    'الثلاثاء',
    'الأربعاء',
    'الخميس',
    'الجمعة',
    'السبت',
    'الأحد',
  ];

  static const List<String> gregorianMonths = [
    'يناير',
    'فبراير',
    'مارس',
    'أبريل',
    'مايو',
    'يونيو',
    'يوليو',
    'أغسطس',
    'سبتمبر',
    'أكتوبر',
    'نوفمبر',
    'ديسمبر',
  ];

  static String weekdayOf(DateTime date) => weekdays[date.weekday - 1];

  /// e.g. "١٤ ربيع الآخر ١٤٤٧ هـ"
  ///
  /// [offsetDays] shifts the calculated date to match local moon sighting,
  /// which routinely differs from the arithmetic calendar by a day either way.
  static String hijriDate({int offsetDays = 0}) {
    final h = HijriCalendar.fromDate(
      DateTime.now().add(Duration(days: offsetDays)),
    );
    return '${h.hDay} ${hijriMonths[h.hMonth - 1]} ${h.hYear} هـ';
  }

  /// e.g. "١٥ أغسطس ٢٠٢٦"
  static String gregorianDate(DateTime date) =>
      '${date.day} ${gregorianMonths[date.month - 1]} ${date.year}';

  /// 12-hour clock with Arabic meridiem, e.g. "٥:٤٢ م".
  static String time(DateTime date) {
    final h = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final m = date.minute.toString().padLeft(2, '0');
    return '$h:$m ${date.hour < 12 ? 'ص' : 'م'}';
  }

  /// "٢ س ١٤ د" — used for the countdown to the next prayer.
  static String untilDuration(Duration d) {
    if (d.isNegative) return '—';
    final hours = d.inHours;
    final minutes = d.inMinutes.remainder(60);
    if (hours > 0) return '$hours س $minutes د';
    if (minutes > 0) return '$minutes د';
    return '${d.inSeconds} ث';
  }

  /// Full countdown including seconds, e.g. "٠١:٢٣:٤٥".
  static String clockDuration(Duration d) {
    if (d.isNegative) d = Duration.zero;
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(d.inHours)}:${two(d.inMinutes.remainder(60))}:'
        '${two(d.inSeconds.remainder(60))}';
  }

  /// Converts Western digits to Arabic-Indic ones (٠١٢٣٤٥٦٧٨٩).
  static String digits(Object value) {
    const eastern = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    return value.toString().split('').map((ch) {
      final code = ch.codeUnitAt(0) - 48;
      return code >= 0 && code <= 9 ? eastern[code] : ch;
    }).join();
  }

  /// Arabic plural agreement for a small set of nouns we repeat often.
  static String verses(int count) {
    if (count == 1) return 'آية واحدة';
    if (count == 2) return 'آيتان';
    if (count <= 10) return '$count آيات';
    return '$count آية';
  }

  /// Used for greetings on the home screen.
  static String greeting(DateTime now) {
    final h = now.hour;
    if (h < 4) return 'قيامٌ مبارك';
    if (h < 12) return 'صباح الخير';
    if (h < 16) return 'طاب يومك';
    if (h < 19) return 'مساء الخير';
    return 'طابت ليلتك';
  }

  /// "الجمعة ١٥ أغسطس" for compact date rows.
  static String shortDate(DateTime date) =>
      '${weekdayOf(date)} ${date.day} ${gregorianMonths[date.month - 1]}';

  static String isoDay(DateTime date) =>
      intl.DateFormat('yyyy-MM-dd').format(date);

  static final RegExp _diacritics = RegExp('[ً-ٰٟۖ-ۭـ]');

  /// Strips harakat and folds the letter shapes users type inconsistently, so
  /// "الاحزاب" matches "الأحزاب" and "احمد" matches "أحمَد".
  static String normalize(String input) {
    return input
        .replaceAll(_diacritics, '')
        .replaceAll(RegExp('[أإآٱ]'), 'ا')
        .replaceAll('ى', 'ي')
        .replaceAll('ة', 'ه')
        .replaceAll('ؤ', 'و')
        .replaceAll('ئ', 'ي')
        .trim()
        .toLowerCase();
  }
}
