import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:quran/quran.dart' as quran;

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_typography.dart';
import '../../core/ui/app_card.dart';
import '../../core/ui/islamic_patterns.dart';
import '../../core/ui/layout.dart';
import '../../core/utils/arabic.dart';
import '../../state/khatmah_controller.dart';
import '../quran/reader_screen.dart';

/// A Qur'an completion plan with a daily portion and a reading streak.
class KhatmahScreen extends StatelessWidget {
  const KhatmahScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final khatmah = context.watch<KhatmahController>();

    return Scaffold(
      backgroundColor: c.background,
      body: Column(
        children: [
          const _Header(),
          Expanded(
            child: khatmah.isActive
                ? _ActivePlan(khatmah: khatmah)
                : const _StartPlan(),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return HeroSurface(
      gradient: c.heroGradient,
      borderRadius: const BorderRadius.vertical(bottom: Radii.xl),
      cell: 44,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(Gap.sm, Gap.sm, Gap.sm, Gap.lg),
          child: Row(
            children: [
              IconButton(
                onPressed: () => Navigator.of(context).maybePop(),
                icon: const Icon(Icons.arrow_back_rounded),
                color: Colors.white,
              ),
              Expanded(
                child: Column(
                  children: [
                    Text(
                      'ختمة القرآن',
                      style: AppFonts.ui(
                        size: 17,
                        weight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      'اقرأ وردك اليومي ولا تنقطع',
                      style: AppFonts.ui(
                        size: 12,
                        color: Colors.white.withValues(alpha: 0.72),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 48),
            ],
          ),
        ),
      ),
    );
  }
}

class _StartPlan extends StatefulWidget {
  const _StartPlan();

  @override
  State<_StartPlan> createState() => _StartPlanState();
}

class _StartPlanState extends State<_StartPlan> {
  int _days = 30;

  static const List<({int days, String label})> _options = [
    (days: 7, label: 'أسبوع'),
    (days: 15, label: 'نصف شهر'),
    (days: 30, label: 'شهر'),
    (days: 60, label: 'شهران'),
    (days: 90, label: 'ثلاثة أشهر'),
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final perDay = (KhatmahController.totalPages / _days).ceil();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(Gap.lg),
      child: Column(
        children: [
          Gap.h16,
          RubElHizb(
            color: c.primarySoft,
            size: 110,
            child: Icon(Icons.flag_rounded, size: 40, color: c.primary),
          ),
          Gap.h24,
          Text(
            'كم تريد أن تستغرق ختمتك؟',
            style: AppFonts.ui(size: 18, weight: FontWeight.w800, color: c.ink),
          ),
          Gap.h8,
          Text(
            'سنحسب لك وردًا يوميًا ونتابع تقدمك تلقائيًا أثناء القراءة.',
            textAlign: TextAlign.center,
            style: AppFonts.ui(size: 13.5, color: c.inkMuted, height: 1.8),
          ),
          Gap.h24,
          Wrap(
            spacing: Gap.sm,
            runSpacing: Gap.sm,
            alignment: WrapAlignment.center,
            children: [
              for (final option in _options)
                GestureDetector(
                  onTap: () => setState(() => _days = option.days),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(
                      horizontal: Gap.lg,
                      vertical: Gap.md,
                    ),
                    decoration: BoxDecoration(
                      color: option.days == _days ? c.primary : c.surface,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: option.days == _days ? c.primary : c.outline,
                      ),
                    ),
                    child: Text(
                      option.label,
                      style: AppFonts.ui(
                        size: 13.5,
                        weight: FontWeight.w700,
                        color: option.days == _days ? c.onPrimary : c.inkMuted,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          Gap.h24,
          AppCard(
            color: c.primarySoft,
            child: Column(
              children: [
                Text(
                  'وردك اليومي',
                  style: AppFonts.ui(size: 13, color: c.inkMuted),
                ),
                Gap.h4,
                Text(
                  '$perDay صفحة',
                  style: AppFonts.ui(
                    size: 30,
                    weight: FontWeight.w800,
                    color: c.primary,
                  ),
                ),
                Gap.h4,
                Text(
                  'ما يعادل ${(perDay / 20).toStringAsFixed(1)} جزء تقريبًا',
                  style: AppFonts.ui(size: 12, color: c.inkFaint),
                ),
              ],
            ),
          ),
          Gap.h24,
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () =>
                  context.read<KhatmahController>().start(targetDays: _days),
              icon: const Icon(Icons.play_arrow_rounded),
              label: const Text('ابدأ الختمة'),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActivePlan extends StatelessWidget {
  const _ActivePlan({required this.khatmah});

  final KhatmahController khatmah;

  /// Maps the plan's page back to a surah and verse so "اقرأ الآن" lands in
  /// the right place.
  ({int surah, int verse}) get _resumePoint {
    final page = (khatmah.page + 1).clamp(1, KhatmahController.totalPages);
    final data = quran.getPageData(page);
    if (data.isEmpty) return (surah: 1, verse: 1);
    final first = data.first;
    return (surah: first['surah'] as int, verse: first['start'] as int);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final ahead = khatmah.pagesAhead;
    final resume = _resumePoint;

    return ListView(
      padding: const EdgeInsets.fromLTRB(Gap.lg, Gap.lg, Gap.lg, Gap.xxl),
      children: [
        AppCard(
          padding: const EdgeInsets.all(Gap.xl),
          child: Column(
            children: [
              SizedBox(
                width: 168,
                height: 168,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox.expand(
                      child: CircularProgressIndicator(
                        value: khatmah.progress,
                        strokeWidth: 12,
                        strokeCap: StrokeCap.round,
                        backgroundColor: c.surfaceAlt,
                        valueColor: AlwaysStoppedAnimation(c.primary),
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${(khatmah.progress * 100).round()}%',
                          style: AppFonts.ui(
                            size: 40,
                            weight: FontWeight.w800,
                            color: c.ink,
                            height: 1.1,
                          ),
                        ),
                        Text(
                          'صفحة ${khatmah.page} من ${KhatmahController.totalPages}',
                          style: AppFonts.ui(size: 11.5, color: c.inkFaint),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Gap.h24,
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: Gap.lg,
                  vertical: Gap.sm,
                ),
                decoration: BoxDecoration(
                  color: ahead >= 0 ? c.primarySoft : c.goldSoft,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  ahead == 0
                      ? 'أنت تمامًا على الجدول'
                      : ahead > 0
                      ? 'أنت متقدم بـ $ahead صفحة — أحسنت'
                      : 'تأخرت ${-ahead} صفحة، يمكنك التعويض اليوم',
                  style: AppFonts.ui(
                    size: 13,
                    weight: FontWeight.w700,
                    color: ahead >= 0 ? c.primary : c.gold,
                  ),
                ),
              ),
            ],
          ),
        ),
        Gap.h16,
        Row(
          children: [
            Expanded(
              child: _Stat(
                label: 'الورد اليومي',
                value: '${khatmah.pagesPerDay}',
                unit: 'صفحة',
                icon: Icons.today_rounded,
              ),
            ),
            Gap.w12,
            Expanded(
              child: _Stat(
                label: 'المتبقّي',
                value: '${khatmah.pagesRemaining}',
                unit: 'صفحة',
                icon: Icons.hourglass_bottom_rounded,
              ),
            ),
            Gap.w12,
            Expanded(
              child: _Stat(
                label: 'التتابع',
                value: '${khatmah.streak}',
                unit: 'يوم',
                icon: Icons.local_fire_department_rounded,
              ),
            ),
          ],
        ),
        Gap.h24,
        const SectionTitle(
          title: 'أيام القراءة',
          icon: Icons.calendar_month_rounded,
        ),
        AppCard(
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  for (final read in khatmah.recentDays())
                    Container(
                      width: 15,
                      height: 30,
                      decoration: BoxDecoration(
                        color: read ? c.primary : c.surfaceAlt,
                        borderRadius: BorderRadius.circular(5),
                      ),
                    ),
                ],
              ),
              Gap.h12,
              Text(
                'آخر ١٤ يومًا — كل عمود يوم قرأت فيه',
                style: AppFonts.ui(size: 11.5, color: c.inkFaint),
              ),
            ],
          ),
        ),
        Gap.h24,
        if (khatmah.projectedFinish != null)
          AppCard(
            child: Row(
              children: [
                Icon(Icons.event_available_rounded, color: c.primary, size: 21),
                Gap.w12,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'موعد الختم المتوقع',
                        style: AppFonts.ui(size: 12, color: c.inkFaint),
                      ),
                      Text(
                        Ar.gregorianDate(khatmah.projectedFinish!),
                        style: AppFonts.ui(
                          size: 15,
                          weight: FontWeight.w800,
                          color: c.ink,
                        ),
                      ),
                    ],
                  ),
                ),
                Pill(label: 'اليوم ${khatmah.dayNumber}'),
              ],
            ),
          ),
        Gap.h24,
        FilledButton.icon(
          onPressed: () => Navigator.of(context).push(
            SurahReaderScreen.route(resume.surah, initialVerse: resume.verse),
          ),
          icon: const Icon(Icons.menu_book_rounded),
          label: Text(
            'اقرأ ورد اليوم — ${quran.getSurahNameArabic(resume.surah)}',
          ),
        ),
        Gap.h8,
        TextButton.icon(
          onPressed: () => _confirmCancel(context),
          icon: const Icon(Icons.delete_outline_rounded, size: 18),
          label: const Text('إنهاء الختمة الحالية'),
          style: TextButton.styleFrom(foregroundColor: c.inkFaint),
        ),
      ],
    );
  }

  Future<void> _confirmCancel(BuildContext context) async {
    final controller = context.read<KhatmahController>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: context.c.surface,
        shape: const RoundedRectangleBorder(borderRadius: Radii.allLg),
        title: const Text('إنهاء الختمة؟'),
        content: const Text(
          'سيتم مسح تقدمك في هذه الختمة، ويبقى سجل أيام القراءة.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('تراجع'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('إنهاء'),
          ),
        ],
      ),
    );
    if (confirmed ?? false) controller.cancel();
  }
}

class _Stat extends StatelessWidget {
  const _Stat({
    required this.label,
    required this.value,
    required this.unit,
    required this.icon,
  });

  final String label;
  final String value;
  final String unit;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: Gap.lg, horizontal: Gap.sm),
      child: Column(
        children: [
          Icon(icon, size: 19, color: c.gold),
          Gap.h8,
          Text(
            value,
            style: AppFonts.ui(
              size: 22,
              weight: FontWeight.w800,
              color: c.ink,
              height: 1.1,
            ),
          ),
          Text(unit, style: AppFonts.ui(size: 10.5, color: c.inkFaint)),
          Gap.h4,
          Text(
            label,
            textAlign: TextAlign.center,
            style: AppFonts.ui(
              size: 11,
              weight: FontWeight.w600,
              color: c.inkMuted,
            ),
          ),
        ],
      ),
    );
  }
}
