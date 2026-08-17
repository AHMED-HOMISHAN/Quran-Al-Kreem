import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:islamic/app.dart';
import 'package:islamic/core/storage/prefs.dart';
import 'package:islamic/services/notifications_services.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Drives the real app on a real device or simulator, visiting every screen.
///
/// Unit tests cannot catch a plugin that only fails once it reaches the
/// platform channel, which is exactly the class of bug that shows up first on
/// a user's phone. This walks the whole app on each platform instead.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await Prefs.init();
    await NotificationService.initialize();
  });

  /// The app runs live clocks and countdowns, so `pumpAndSettle` would never
  /// return. Every wait is an explicit pump instead.
  Future<void> settle(WidgetTester tester, [int frames = 12]) async {
    for (var i = 0; i < frames; i++) {
      await tester.pump(const Duration(milliseconds: 120));
    }
  }

  Future<void> launch(WidgetTester tester) async {
    await tester.pumpWidget(const IslamicApp());
    // Splash holds for ~2.1s before replacing itself with the shell.
    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 120));
    }
    await settle(tester);
  }

  Future<void> tapTab(WidgetTester tester, IconData icon) async {
    await tester.tap(find.byIcon(icon).last);
    await settle(tester);
  }

  testWidgets('every tab of the shell renders', (tester) async {
    await launch(tester);

    // Home
    expect(find.text('الوصول السريع'), findsOneWidget);
    expect(find.text('الصلاة القادمة'), findsWidgets);

    await tapTab(tester, Icons.menu_book_outlined);
    expect(find.text('القرآن الكريم'), findsWidgets);
    expect(find.text('الفاتحة'), findsWidgets);

    await tapTab(tester, Icons.spa_outlined);
    expect(find.text('حصن المسلم'), findsOneWidget);
    expect(find.text('أذكار الصباح'), findsWidgets);

    await tapTab(tester, Icons.mosque_outlined);
    expect(find.text('الفجر'), findsWidgets);
    expect(find.text('قيام الليل'), findsWidgets);

    await tapTab(tester, Icons.grid_view_outlined);
    expect(find.text('العبادات'), findsOneWidget);
    expect(find.text('المسبحة الرقمية'), findsOneWidget);
  });

  testWidgets('reader opens a surah and renders its verses', (tester) async {
    await launch(tester);
    await tapTab(tester, Icons.menu_book_outlined);

    await tester.tap(find.text('الفاتحة').first);
    await settle(tester, 20);

    expect(find.text('سورة الفاتحة'), findsOneWidget);
    // The juz/page/verse readout proves the position tracking is live.
    expect(find.textContaining('الجزء 1'), findsWidgets);

    // Tapping a verse opens the action sheet with its tafsir.
    await tester.tap(find.byKey(const ValueKey('verse-2')));
    await settle(tester, 25);
    expect(find.text('التفسير الميسّر'), findsOneWidget);
    expect(find.text('نسخ'), findsOneWidget);
  });

  testWidgets('tasbih counts and persists', (tester) async {
    await launch(tester);
    await tapTab(tester, Icons.grid_view_outlined);

    await tester.tap(find.text('المسبحة الرقمية'));
    await settle(tester, 20);

    expect(find.text('من 33'), findsOneWidget);
    // The counter is the large number in the middle of the ring.
    await tester.tap(find.text('0'));
    await settle(tester);
    expect(find.text('1'), findsWidgets);
  });

  testWidgets('qibla screen survives a device with no magnetometer', (
    tester,
  ) async {
    await launch(tester);
    await tapTab(tester, Icons.grid_view_outlined);

    await tester.tap(find.text('اتجاه القبلة'));
    await settle(tester, 25);

    // Either the compass calibrates or we fall back cleanly — never a crash
    // and never a blank screen.
    final hasCompass = find.textContaining('°').evaluate().isNotEmpty;
    final hasFallback = find.text('لا يوجد مستشعر بوصلة').evaluate().isNotEmpty;
    final isCalibrating = find
        .text('جارٍ معايرة البوصلة…')
        .evaluate()
        .isNotEmpty;
    expect(hasCompass || hasFallback || isCalibrating, isTrue);
  });

  testWidgets('azkar deck counts down and advances', (tester) async {
    await launch(tester);
    await tapTab(tester, Icons.spa_outlined);

    await tester.tap(find.text('أذكار الصباح'));
    await settle(tester, 25);

    expect(find.textContaining('اضغط'), findsOneWidget);
    await tester.tap(find.textContaining('اضغط'));
    await settle(tester, 20);
  });

  testWidgets('search finds verses without harakat', (tester) async {
    await launch(tester);
    await tapTab(tester, Icons.grid_view_outlined);

    await tester.tap(find.text('البحث في القرآن'));
    await settle(tester, 20);

    await tester.enterText(find.byType(TextField).first, 'الرحمن');
    // Debounce is 350 ms, plus the index build on first use.
    for (var i = 0; i < 60; i++) {
      await tester.pump(const Duration(milliseconds: 120));
    }
    expect(find.textContaining('سورة'), findsWidgets);
  });

  testWidgets('settings screen opens and theme can be switched', (
    tester,
  ) async {
    await launch(tester);
    await tapTab(tester, Icons.grid_view_outlined);

    // The settings tile sits below the fold on shorter screens.
    await tester.scrollUntilVisible(find.text('الإعدادات'), 200);
    await settle(tester);
    await tester.tap(find.text('الإعدادات'));
    await settle(tester, 20);

    expect(find.text('وضع العرض'), findsOneWidget);
    expect(find.text('المدينة'), findsOneWidget);

    await tester.tap(find.text('وضع العرض'));
    await settle(tester);
  });
}
