/// A curated pool for "آية اليوم".
///
/// Hand-picked rather than random across all 6,236 verses so the daily card
/// always lands on something short enough to read at a glance and meaningful
/// out of context.
const List<({int surah, int verse})> kDailyVerses = [
  (surah: 2, verse: 152), // فاذكروني أذكركم
  (surah: 2, verse: 186), // وإذا سألك عبادي عني
  (surah: 2, verse: 216), // وعسى أن تكرهوا شيئا
  (surah: 2, verse: 255), // آية الكرسي
  (surah: 2, verse: 286), // لا يكلف الله نفسا إلا وسعها
  (surah: 3, verse: 26), // قل اللهم مالك الملك
  (surah: 3, verse: 159), // فبما رحمة من الله لنت لهم
  (surah: 3, verse: 173), // حسبنا الله ونعم الوكيل
  (surah: 3, verse: 200), // يا أيها الذين آمنوا اصبروا
  (surah: 4, verse: 110), // ومن يعمل سوءا أو يظلم نفسه
  (surah: 5, verse: 35), // اتقوا الله وابتغوا إليه الوسيلة
  (surah: 6, verse: 59), // وعنده مفاتح الغيب
  (surah: 7, verse: 56), // إن رحمت الله قريب من المحسنين
  (surah: 7, verse: 96), // ولو أن أهل القرى آمنوا واتقوا
  (surah: 8, verse: 46), // وأطيعوا الله ورسوله ولا تنازعوا
  (surah: 9, verse: 51), // قل لن يصيبنا إلا ما كتب الله لنا
  (surah: 10, verse: 62), // ألا إن أولياء الله لا خوف عليهم
  (surah: 11, verse: 88), // وما توفيقي إلا بالله
  (surah: 12, verse: 87), // ولا تيأسوا من روح الله
  (surah: 13, verse: 28), // ألا بذكر الله تطمئن القلوب
  (surah: 14, verse: 7), // لئن شكرتم لأزيدنكم
  (surah: 15, verse: 49), // نبئ عبادي أني أنا الغفور الرحيم
  (surah: 16, verse: 97), // من عمل صالحا من ذكر أو أنثى
  (surah: 16, verse: 128), // إن الله مع الذين اتقوا
  (surah: 17, verse: 80), // رب أدخلني مدخل صدق
  (surah: 18, verse: 46), // المال والبنون زينة الحياة الدنيا
  (surah: 20, verse: 114), // وقل رب زدني علما
  (surah: 21, verse: 87), // لا إله إلا أنت سبحانك
  (surah: 23, verse: 118), // وقل رب اغفر وارحم
  (surah: 25, verse: 74), // ربنا هب لنا من أزواجنا
  (surah: 26, verse: 80), // وإذا مرضت فهو يشفين
  (surah: 28, verse: 24), // رب إني لما أنزلت إلي من خير فقير
  (surah: 29, verse: 69), // والذين جاهدوا فينا لنهدينهم سبلنا
  (surah: 33, verse: 41), // اذكروا الله ذكرا كثيرا
  (surah: 39, verse: 53), // لا تقنطوا من رحمة الله
  (surah: 40, verse: 60), // ادعوني أستجب لكم
  (surah: 41, verse: 34), // ادفع بالتي هي أحسن
  (surah: 42, verse: 30), // وما أصابكم من مصيبة
  (surah: 47, verse: 7), // إن تنصروا الله ينصركم
  (surah: 49, verse: 13), // إن أكرمكم عند الله أتقاكم
  (surah: 51, verse: 56), // وما خلقت الجن والإنس إلا ليعبدون
  (surah: 55, verse: 60), // هل جزاء الإحسان إلا الإحسان
  (surah: 57, verse: 4), // وهو معكم أين ما كنتم
  (surah: 59, verse: 19), // ولا تكونوا كالذين نسوا الله
  (surah: 64, verse: 11), // ومن يؤمن بالله يهد قلبه
  (surah: 65, verse: 2), // ومن يتق الله يجعل له مخرجا
  (surah: 65, verse: 3), // ومن يتوكل على الله فهو حسبه
  (surah: 65, verse: 7), // سيجعل الله بعد عسر يسرا
  (surah: 93, verse: 5), // ولسوف يعطيك ربك فترضى
  (surah: 94, verse: 6), // إن مع العسر يسرا
];

/// Deterministic pick so everyone opening the app on the same day sees the
/// same verse, and it does not reshuffle on every rebuild.
({int surah, int verse}) verseOfTheDay([DateTime? now]) {
  final date = now ?? DateTime.now();
  final dayNumber = date.difference(DateTime(date.year)).inDays;
  return kDailyVerses[(dayNumber + date.year) % kDailyVerses.length];
}
