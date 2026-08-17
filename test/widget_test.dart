import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:islamic/core/storage/prefs.dart';
import 'package:islamic/core/theme/app_theme.dart';
import 'package:islamic/core/ui/layout.dart';
import 'package:islamic/core/utils/arabic.dart';
import 'package:islamic/data/models/surah_info.dart';
import 'package:islamic/data/static/asma_ul_husna.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await Prefs.init();
  });

  testWidgets('shared widgets resolve the AppColors theme extension', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ar'),
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        home: const Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            body: EmptyState(
              icon: Icons.bookmark_border_rounded,
              title: 'لا توجد آيات محفوظة',
              message: 'اضغط على أي آية ثم اختر حفظ.',
            ),
          ),
        ),
      ),
    );

    expect(find.text('لا توجد آيات محفوظة'), findsOneWidget);
  });

  test('surah metadata covers the whole mushaf', () {
    expect(SurahInfo.all, hasLength(114));
    expect(SurahInfo.of(1).name, 'الفاتحة');
    expect(SurahInfo.of(2).verseCount, 286);
    // Al-Fatihah counts the basmala as a verse; At-Tawbah has none.
    expect(SurahInfo.of(1).showsBasmala, isFalse);
    expect(SurahInfo.of(9).showsBasmala, isFalse);
    expect(SurahInfo.of(2).showsBasmala, isTrue);
  });

  test('there are ninety-nine names', () {
    expect(kAsmaUlHusna, hasLength(99));
  });

  test('arabic normalisation folds hamza and taa marbuta', () {
    expect(Ar.normalize('الأحزاب'), Ar.normalize('الاحزاب'));
    expect(Ar.normalize('البقرة'), Ar.normalize('البقره'));
  });

  test('countdown formatting pads to a clock', () {
    expect(
      Ar.clockDuration(const Duration(hours: 1, minutes: 2, seconds: 3)),
      '01:02:03',
    );
    expect(Ar.clockDuration(const Duration(seconds: -5)), '00:00:00');
  });
}
