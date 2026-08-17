import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:quran/quran.dart' as quran;

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_typography.dart';
import '../../core/ui/app_card.dart';
import '../../core/ui/islamic_patterns.dart';
import '../../core/ui/layout.dart';
import '../../core/ui/periodic_builder.dart';
import '../../core/utils/arabic.dart';
import '../../data/models/azkar.dart';
import '../../data/static/daily_verses.dart';
import '../../state/bookmarks_controller.dart';
import '../../state/khatmah_controller.dart';
import '../../state/settings_controller.dart';
import '../azkar/azkar_reader_screen.dart';
import '../khatmah/khatmah_screen.dart';
import '../names/asma_screen.dart';
import '../prayer/qibla_screen.dart';
import '../prayer/widgets/next_prayer_card.dart';
import '../quran/reader_screen.dart';
import '../quran/widgets/ayah_sheet.dart';
import '../settings/settings_screen.dart';
import 'widgets/notification_prompt.dart';
import '../tasbih/tasbih_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.onNavigateTab});

  /// Lets home tiles switch the shell's tab instead of pushing a duplicate
  /// screen on top of the navigation bar.
  final ValueChanged<int> onNavigateTab;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Scaffold(
      backgroundColor: c.background,
      body: ListView(
        padding: const EdgeInsets.only(bottom: 110),
        children: [
          const _HomeHeader(),
          Transform.translate(
            offset: const Offset(0, -56),
            child: Padding(
              padding: kPagePadding,
              child: NextPrayerCard(onTap: () => onNavigateTab(3)),
            ),
          ),
          Transform.translate(
            offset: const Offset(0, -34),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: kPagePadding,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const NotificationPrompt(),
                      _ContinueReadingCard(onBrowse: () => onNavigateTab(1)),
                    ],
                  ),
                ),
                Gap.h24,
                Padding(
                  padding: kPagePadding,
                  child: _QuickActions(onNavigateTab: onNavigateTab),
                ),
                Gap.h24,
                const Padding(padding: kPagePadding, child: _VerseOfTheDay()),
                Gap.h24,
                const Padding(padding: kPagePadding, child: _KhatmahStrip()),
                Gap.h24,
                Padding(
                  padding: kPagePadding,
                  child: _AzkarShortcuts(onSeeAll: () => onNavigateTab(2)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Greeting, both calendars, and a live clock.
class _HomeHeader extends StatelessWidget {
  const _HomeHeader();

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final settings = context.watch<SettingsController>();
    final now = DateTime.now();

    return HeroSurface(
      gradient: c.heroGradient,
      borderRadius: const BorderRadius.vertical(bottom: Radii.xl),
      cell: 60,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(Gap.lg, Gap.sm, Gap.lg, 76),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          Ar.greeting(now),
                          style: AppFonts.ui(
                            size: 22,
                            weight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          Ar.hijriDate(offsetDays: settings.hijriOffset),
                          style: AppFonts.ui(
                            size: 13,
                            color: c.gold,
                            weight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _HeaderButton(
                    icon: switch (settings.themeMode) {
                      ThemeMode.light => Icons.light_mode_rounded,
                      ThemeMode.dark => Icons.dark_mode_rounded,
                      ThemeMode.system => Icons.brightness_auto_rounded,
                    },
                    tooltip: 'المظهر',
                    onTap: context.read<SettingsController>().cycleThemeMode,
                  ),
                  Gap.w8,
                  _HeaderButton(
                    icon: Icons.settings_outlined,
                    tooltip: 'الإعدادات',
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const SettingsScreen()),
                    ),
                  ),
                ],
              ),
              Gap.h16,
              Row(
                children: [
                  PeriodicBuilder(
                    interval: const Duration(seconds: 20),
                    builder: (context) => Text(
                      Ar.time(DateTime.now()),
                      style: AppFonts.ui(
                        size: 15,
                        weight: FontWeight.w700,
                        color: Colors.white.withValues(alpha: 0.9),
                      ),
                    ),
                  ),
                  Gap.w8,
                  Container(
                    width: 4,
                    height: 4,
                    decoration: BoxDecoration(
                      color: c.gold,
                      shape: BoxShape.circle,
                    ),
                  ),
                  Gap.w8,
                  Text(
                    Ar.shortDate(now),
                    style: AppFonts.ui(
                      size: 13,
                      color: Colors.white.withValues(alpha: 0.7),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeaderButton extends StatelessWidget {
  const _HeaderButton({
    required this.icon,
    required this.onTap,
    required this.tooltip,
  });

  final IconData icon;
  final VoidCallback onTap;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.white.withValues(alpha: 0.14),
        shape: const CircleBorder(),
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: Padding(
            padding: const EdgeInsets.all(9),
            child: Icon(icon, size: 20, color: Colors.white),
          ),
        ),
      ),
    );
  }
}

class _ContinueReadingCard extends StatelessWidget {
  const _ContinueReadingCard({required this.onBrowse});

  final VoidCallback onBrowse;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final bookmarks = context.watch<BookmarksController>();

    if (!bookmarks.hasLastRead) {
      return Pressable(
        onTap: onBrowse,
        child: AppCard(
          child: Row(
            children: [
              RubElHizb(
                color: c.primarySoft,
                size: 48,
                child: Icon(
                  Icons.menu_book_rounded,
                  size: 20,
                  color: c.primary,
                ),
              ),
              Gap.w12,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'ابدأ رحلتك مع القرآن',
                      style: AppFonts.ui(
                        size: 15,
                        weight: FontWeight.w800,
                        color: c.ink,
                      ),
                    ),
                    Text(
                      'اختر سورة وسنحفظ لك موضعك تلقائيًا',
                      style: AppFonts.ui(size: 12, color: c.inkFaint),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: c.inkFaint),
            ],
          ),
        ),
      );
    }

    final surah = bookmarks.lastReadSurah!;
    final verse = bookmarks.lastReadVerse ?? 1;
    final progress = verse / quran.getVerseCount(surah);

    return Pressable(
      onTap: () => Navigator.of(
        context,
      ).push(SurahReaderScreen.route(surah, initialVerse: verse)),
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(
                  Icons.play_circle_fill_rounded,
                  size: 20,
                  color: c.primary,
                ),
                Gap.w8,
                Text(
                  'متابعة القراءة',
                  style: AppFonts.ui(
                    size: 12,
                    weight: FontWeight.w700,
                    color: c.inkMuted,
                  ),
                ),
                const Spacer(),
                Pill(
                  label: 'صفحة ${quran.getPageNumber(surah, verse)}',
                  color: c.primary,
                  background: c.primarySoft,
                ),
              ],
            ),
            Gap.h12,
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  quran.getSurahNameArabic(surah),
                  style: AppFonts.display(
                    size: 26,
                    weight: FontWeight.w700,
                    color: c.ink,
                  ),
                ),
                Gap.w8,
                Padding(
                  padding: const EdgeInsets.only(bottom: 5),
                  child: Text(
                    'الآية $verse',
                    style: AppFonts.ui(size: 12, color: c.inkFaint),
                  ),
                ),
              ],
            ),
            Gap.h12,
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 6,
                backgroundColor: c.surfaceAlt,
                valueColor: AlwaysStoppedAnimation(c.primary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions({required this.onNavigateTab});

  final ValueChanged<int> onNavigateTab;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final tiles = <_QuickTile>[
      _QuickTile(
        label: 'المصحف',
        icon: Icons.menu_book_rounded,
        color: c.primary,
        onTap: () => onNavigateTab(1),
      ),
      _QuickTile(
        label: 'المسبحة',
        icon: Icons.radio_button_checked_rounded,
        color: c.gold,
        onTap: () => _push(context, const TasbihScreen()),
      ),
      _QuickTile(
        label: 'القبلة',
        icon: Icons.explore_rounded,
        color: c.primary,
        onTap: () => _push(context, const QiblaScreen()),
      ),
      _QuickTile(
        label: 'أسماء الله',
        icon: Icons.auto_awesome_rounded,
        color: c.gold,
        onTap: () => _push(context, const AsmaScreen()),
      ),
      _QuickTile(
        label: 'الختمة',
        icon: Icons.timeline_rounded,
        color: c.primary,
        onTap: () => _push(context, const KhatmahScreen()),
      ),
      _QuickTile(
        label: 'الأذكار',
        icon: Icons.spa_rounded,
        color: c.gold,
        onTap: () => onNavigateTab(2),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionTitle(title: 'الوصول السريع'),
        GridView.count(
          crossAxisCount: 3,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          // Without this a nested BoxScrollView silently inherits the screen's
          // safe-area insets and leaves a gap above and below the grid.
          padding: EdgeInsets.zero,
          mainAxisSpacing: Gap.md,
          crossAxisSpacing: Gap.md,
          childAspectRatio: 1.02,
          children: tiles,
        ),
      ],
    );
  }

  static void _push(BuildContext context, Widget screen) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
  }
}

class _QuickTile extends StatelessWidget {
  const _QuickTile({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Pressable(
      onTap: onTap,
      child: AppCard(
        padding: const EdgeInsets.all(Gap.md),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: Radii.allMd,
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            Gap.h8,
            Text(
              label,
              textAlign: TextAlign.center,
              style: AppFonts.ui(
                size: 12.5,
                weight: FontWeight.w700,
                color: c.ink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VerseOfTheDay extends StatelessWidget {
  const _VerseOfTheDay();

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final pick = verseOfTheDay();
    final text = quran.getVerse(pick.surah, pick.verse, verseEndSymbol: false);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionTitle(title: 'آية اليوم', icon: Icons.wb_sunny_rounded),
        Pressable(
          onTap: () =>
              showAyahSheet(context, surah: pick.surah, verse: pick.verse),
          child: AppCard(
            color: c.primarySoft,
            border: Border.all(color: c.gold.withValues(alpha: 0.35)),
            padding: const EdgeInsets.all(Gap.xl),
            child: Column(
              children: [
                Text(
                  '﴿ $text ﴾',
                  textAlign: TextAlign.center,
                  style: AppFonts.display(size: 21, color: c.ink, height: 2.0),
                ),
                Gap.h16,
                ArabesqueDivider(color: c.gold.withValues(alpha: 0.5)),
                Gap.h12,
                Text(
                  'سورة ${quran.getSurahNameArabic(pick.surah)} • '
                  'الآية ${pick.verse}',
                  style: AppFonts.ui(
                    size: 12,
                    weight: FontWeight.w700,
                    color: c.primary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _KhatmahStrip extends StatelessWidget {
  const _KhatmahStrip();

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final khatmah = context.watch<KhatmahController>();

    return Pressable(
      onTap: () => Navigator.of(
        context,
      ).push(MaterialPageRoute(builder: (_) => const KhatmahScreen())),
      child: AppCard(
        child: Row(
          children: [
            SizedBox(
              width: 52,
              height: 52,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CircularProgressIndicator(
                    value: khatmah.isActive ? khatmah.progress : 0,
                    strokeWidth: 5,
                    backgroundColor: c.surfaceAlt,
                    valueColor: AlwaysStoppedAnimation(c.gold),
                  ),
                  Text(
                    khatmah.isActive
                        ? '${(khatmah.progress * 100).round()}%'
                        : '—',
                    style: AppFonts.ui(
                      size: 11,
                      weight: FontWeight.w800,
                      color: c.ink,
                    ),
                  ),
                ],
              ),
            ),
            Gap.w12,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    khatmah.isActive ? 'ختمتك الحالية' : 'ابدأ ختمة جديدة',
                    style: AppFonts.ui(
                      size: 15,
                      weight: FontWeight.w800,
                      color: c.ink,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    khatmah.isActive
                        ? 'صفحة ${khatmah.page} من ${KhatmahController.totalPages}'
                              ' • ورد اليوم ${khatmah.pagesPerDay} صفحة'
                        : 'حدّد هدفك واقرأ وردًا يوميًا',
                    style: AppFonts.ui(size: 12, color: c.inkFaint),
                  ),
                ],
              ),
            ),
            if (khatmah.streak > 0)
              Pill(
                label: '${khatmah.streak} يوم',
                icon: Icons.local_fire_department_rounded,
                color: c.gold,
                background: c.goldSoft,
              ),
          ],
        ),
      ),
    );
  }
}

class _AzkarShortcuts extends StatelessWidget {
  const _AzkarShortcuts({required this.onSeeAll});

  final VoidCallback onSeeAll;

  @override
  Widget build(BuildContext context) {
    // Morning azkar before noon, evening azkar after — whichever is timely
    // gets the leading position.
    final morningFirst = DateTime.now().hour < 14;
    final categories = [
      AzkarCategory.all.firstWhere((c) => c.key == 'chapters'),
      AzkarCategory.all.firstWhere((c) => c.key == 'chapters1'),
    ];
    if (!morningFirst) categories.insert(0, categories.removeLast());

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(
          title: 'أذكار اليوم',
          actionLabel: 'الكل',
          onAction: onSeeAll,
        ),
        Row(
          children: [
            for (final category in categories) ...[
              Expanded(child: _AzkarTile(category: category)),
              if (category != categories.last) Gap.w12,
            ],
          ],
        ),
      ],
    );
  }
}

class _AzkarTile extends StatelessWidget {
  const _AzkarTile({required this.category});

  final AzkarCategory category;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Pressable(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => AzkarReaderScreen(category: category),
        ),
      ),
      child: AppCard(
        padding: const EdgeInsets.all(Gap.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(category.icon, color: c.primary, size: 26),
            Gap.h12,
            Text(
              category.title,
              style: AppFonts.ui(
                size: 14,
                weight: FontWeight.w800,
                color: c.ink,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              category.subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppFonts.ui(size: 11, color: c.inkFaint),
            ),
          ],
        ),
      ),
    );
  }
}
