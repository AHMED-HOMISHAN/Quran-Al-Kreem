import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_typography.dart';
import '../../core/ui/app_card.dart';
import '../../core/ui/islamic_patterns.dart';
import '../../core/ui/layout.dart';
import '../../state/bookmarks_controller.dart';
import '../../state/khatmah_controller.dart';
import '../../state/tasbih_controller.dart';
import '../bookmarks/bookmarks_screen.dart';
import '../khatmah/khatmah_screen.dart';
import '../names/asma_screen.dart';
import '../prayer/qibla_screen.dart';
import '../search/search_screen.dart';
import '../settings/settings_screen.dart';
import '../tasbih/tasbih_screen.dart';

/// Everything that does not deserve its own tab.
class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final bookmarks = context.watch<BookmarksController>();
    final khatmah = context.watch<KhatmahController>();
    final tasbih = context.watch<TasbihController>();

    return Scaffold(
      backgroundColor: c.background,
      body: ListView(
        padding: const EdgeInsets.only(bottom: 110),
        children: [
          _Header(
            bookmarks: bookmarks.count,
            streak: khatmah.streak,
            tasbih: tasbih.lifetime,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(Gap.lg, Gap.xl, Gap.lg, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SectionTitle(title: 'العبادات'),
                _Tile(
                  icon: Icons.radio_button_checked_rounded,
                  title: 'المسبحة الرقمية',
                  subtitle: 'عدّاد تسبيح مع اهتزاز وحفظ تلقائي',
                  screen: const TasbihScreen(),
                ),
                Gap.h8,
                _Tile(
                  icon: Icons.explore_rounded,
                  title: 'اتجاه القبلة',
                  subtitle: 'بوصلة تعمل دون إنترنت أو موقع',
                  screen: const QiblaScreen(),
                ),
                Gap.h8,
                _Tile(
                  icon: Icons.auto_awesome_rounded,
                  title: 'أسماء الله الحسنى',
                  subtitle: '٩٩ اسمًا مع معانيها',
                  screen: const AsmaScreen(),
                ),
                Gap.h24,
                const SectionTitle(title: 'القرآن'),
                _Tile(
                  icon: Icons.timeline_rounded,
                  title: 'ختمة القرآن',
                  subtitle: khatmah.isActive
                      ? 'صفحة ${khatmah.page} من ${KhatmahController.totalPages}'
                      : 'ابدأ خطة ختمة وتابع وردك',
                  screen: const KhatmahScreen(),
                ),
                Gap.h8,
                _Tile(
                  icon: Icons.bookmark_rounded,
                  title: 'الآيات المحفوظة',
                  subtitle: '${bookmarks.count} آية محفوظة',
                  screen: const BookmarksScreen(),
                ),
                Gap.h8,
                _Tile(
                  icon: Icons.manage_search_rounded,
                  title: 'البحث في القرآن',
                  subtitle: 'ابحث بدون تشكيل في كامل المصحف',
                  screen: const SearchScreen(),
                ),
                Gap.h24,
                const SectionTitle(title: 'التطبيق'),
                _Tile(
                  icon: Icons.settings_outlined,
                  title: 'الإعدادات',
                  subtitle: 'المظهر، الخط، المدينة، التنبيهات',
                  screen: const SettingsScreen(),
                ),
                Gap.h8,
                _Tile(
                  icon: Icons.ios_share_rounded,
                  title: 'شارك التطبيق',
                  subtitle: 'الدال على الخير كفاعله',
                  onTap: () => SharePlus.instance.share(
                    ShareParams(
                      text: 'تطبيق آيات — القرآن الكريم وأذكار ومواقيت الصلاة',
                    ),
                  ),
                ),
                Gap.h24,
                Center(
                  child: Column(
                    children: [
                      ArabesqueDivider(color: c.outline),
                      Gap.h12,
                      Text(
                        // Keep in step with `version:` in pubspec.yaml.
                        'آيات · الإصدار 2.0.0',
                        style: AppFonts.ui(size: 12, color: c.inkFaint),
                      ),
                      Text(
                        'تطوير AHMED SAMEER',
                        style: AppFonts.ui(size: 11, color: c.inkFaint),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.bookmarks,
    required this.streak,
    required this.tasbih,
  });

  final int bookmarks;
  final int streak;
  final int tasbih;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return HeroSurface(
      gradient: c.heroGradient,
      borderRadius: const BorderRadius.vertical(bottom: Radii.xl),
      cell: 56,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(Gap.lg, Gap.lg, Gap.lg, Gap.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'المزيد',
                style: AppFonts.display(
                  size: 28,
                  weight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              Gap.h16,
              Row(
                children: [
                  Expanded(
                    child: _Metric(
                      label: 'آية محفوظة',
                      value: '$bookmarks',
                      icon: Icons.bookmark_rounded,
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 34,
                    color: Colors.white.withValues(alpha: 0.2),
                  ),
                  Expanded(
                    child: _Metric(
                      label: 'يوم تتابع',
                      value: '$streak',
                      icon: Icons.local_fire_department_rounded,
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 34,
                    color: Colors.white.withValues(alpha: 0.2),
                  ),
                  Expanded(
                    child: _Metric(
                      label: 'تسبيحة',
                      value: '$tasbih',
                      icon: Icons.radio_button_checked_rounded,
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

class _Metric extends StatelessWidget {
  const _Metric({required this.label, required this.value, required this.icon});

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Column(
      children: [
        Icon(icon, size: 17, color: c.gold),
        Gap.h4,
        Text(
          value,
          style: AppFonts.ui(
            size: 19,
            weight: FontWeight.w800,
            color: Colors.white,
            height: 1.1,
          ),
        ),
        Text(
          label,
          style: AppFonts.ui(
            size: 10.5,
            color: Colors.white.withValues(alpha: 0.7),
          ),
        ),
      ],
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.screen,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Widget? screen;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Pressable(
      onTap:
          onTap ??
          () => Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (_) => screen!)),
      child: AppCard(
        padding: const EdgeInsets.symmetric(
          horizontal: Gap.lg,
          vertical: Gap.md,
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: c.primarySoft,
                borderRadius: Radii.allSm,
              ),
              child: Icon(icon, size: 21, color: c.primary),
            ),
            Gap.w12,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppFonts.ui(
                      size: 15,
                      weight: FontWeight.w700,
                      color: c.ink,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppFonts.ui(size: 11.5, color: c.inkFaint),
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
}
