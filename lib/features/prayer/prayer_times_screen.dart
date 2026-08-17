import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_typography.dart';
import '../../core/ui/app_card.dart';
import '../../core/ui/islamic_patterns.dart';
import '../../core/ui/layout.dart';
import '../../core/utils/arabic.dart';
import '../../state/prayer_controller.dart';
import '../../state/settings_controller.dart';
import 'city_picker_screen.dart';
import 'qibla_screen.dart';
import 'widgets/next_prayer_card.dart';

/// Today's timetable for the chosen city, computed offline.
class PrayerTimesScreen extends StatelessWidget {
  const PrayerTimesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final prayer = context.watch<PrayerController>();
    final now = DateTime.now();

    return Scaffold(
      backgroundColor: c.background,
      body: ListView(
        padding: const EdgeInsets.only(bottom: 110),
        children: [
          _Header(city: prayer.city.name, country: prayer.city.country),
          Transform.translate(
            offset: const Offset(0, -46),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Padding(padding: kPagePadding, child: NextPrayerCard()),
                Gap.h24,
                Padding(
                  padding: kPagePadding,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SectionTitle(
                        title: 'مواقيت ${Ar.weekdayOf(now)}',
                        icon: Icons.schedule_rounded,
                      ),
                      AppCard(
                        padding: const EdgeInsets.symmetric(vertical: Gap.xs),
                        child: Column(
                          children: [
                            for (final slot in prayer.schedule)
                              _SlotRow(
                                slot: slot,
                                isCurrent:
                                    slot.isPrayer &&
                                    slot.prayer == prayer.currentPrayer,
                                isNext: slot.prayer == prayer.nextPrayer,
                                isLast: slot == prayer.schedule.last,
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Gap.h24,
                const Padding(padding: kPagePadding, child: _NightCard()),
                Gap.h24,
                Padding(
                  padding: kPagePadding,
                  child: Pressable(
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const QiblaScreen()),
                    ),
                    child: AppCard(
                      child: Row(
                        children: [
                          Container(
                            width: 46,
                            height: 46,
                            decoration: BoxDecoration(
                              color: c.goldSoft,
                              borderRadius: Radii.allMd,
                            ),
                            child: Icon(
                              Icons.explore_rounded,
                              color: c.gold,
                              size: 24,
                            ),
                          ),
                          Gap.w12,
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'اتجاه القبلة',
                                  style: AppFonts.ui(
                                    size: 15,
                                    weight: FontWeight.w800,
                                    color: c.ink,
                                  ),
                                ),
                                Text(
                                  'بوصلة تعمل بمستشعر الجهاز',
                                  style: AppFonts.ui(
                                    size: 11.5,
                                    color: c.inkFaint,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(Icons.chevron_right_rounded, color: c.inkFaint),
                        ],
                      ),
                    ),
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
  const _Header({required this.city, required this.country});

  final String city;
  final String country;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final now = DateTime.now();

    return HeroSurface(
      gradient: c.heroGradient,
      borderRadius: const BorderRadius.vertical(bottom: Radii.xl),
      cell: 58,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(Gap.lg, Gap.lg, Gap.lg, 66),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'مواقيت الصلاة',
                      style: AppFonts.display(
                        size: 26,
                        weight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    Gap.h4,
                    Text(
                      Ar.hijriDate(
                        offsetDays: context
                            .watch<SettingsController>()
                            .hijriOffset,
                      ),
                      style: AppFonts.ui(
                        size: 13,
                        weight: FontWeight.w600,
                        color: c.gold,
                      ),
                    ),
                    Text(
                      Ar.gregorianDate(now),
                      style: AppFonts.ui(
                        size: 11.5,
                        color: Colors.white.withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                ),
              ),
              Pressable(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const CityPickerScreen()),
                ),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: Gap.md,
                    vertical: Gap.sm,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.place_rounded,
                        size: 16,
                        color: Colors.white,
                      ),
                      Gap.w4,
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            city,
                            style: AppFonts.ui(
                              size: 13,
                              weight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            country,
                            style: AppFonts.ui(
                              size: 10,
                              color: Colors.white.withValues(alpha: 0.7),
                            ),
                          ),
                        ],
                      ),
                      Gap.w4,
                      Icon(Icons.expand_more_rounded, size: 16, color: c.gold),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SlotRow extends StatelessWidget {
  const _SlotRow({
    required this.slot,
    required this.isCurrent,
    required this.isNext,
    required this.isLast,
  });

  final PrayerSlot slot;
  final bool isCurrent;
  final bool isNext;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final highlighted = isNext || isCurrent;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: Gap.md, vertical: 12),
      decoration: BoxDecoration(
        color: isNext ? c.primarySoft : Colors.transparent,
        borderRadius: Radii.allMd,
        border: isLast
            ? null
            : Border(
                bottom: BorderSide(color: c.outline.withValues(alpha: 0.6)),
              ),
      ),
      child: Row(
        children: [
          Icon(
            slot.icon,
            size: 20,
            color: slot.isPrayer
                ? (highlighted ? c.primary : c.inkMuted)
                : c.gold,
          ),
          Gap.w12,
          Text(
            slot.label,
            style: AppFonts.ui(
              size: 15,
              weight: highlighted ? FontWeight.w800 : FontWeight.w600,
              color: slot.isPrayer ? c.ink : c.inkMuted,
            ),
          ),
          if (isNext) ...[
            Gap.w8,
            Pill(label: 'التالية', color: c.onPrimary, background: c.primary),
          ] else if (isCurrent) ...[
            Gap.w8,
            Pill(label: 'الحالية', color: c.gold, background: c.goldSoft),
          ],
          const Spacer(),
          Text(
            Ar.time(slot.time),
            style: AppFonts.ui(
              size: 15,
              weight: FontWeight.w800,
              color: highlighted ? c.primary : c.inkMuted,
            ),
          ),
        ],
      ),
    );
  }
}

/// Midnight and the last third — the windows for qiyam.
class _NightCard extends StatelessWidget {
  const _NightCard();

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final sunnah = context.watch<PrayerController>().sunnah;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionTitle(title: 'قيام الليل', icon: Icons.nightlight_round),
        AppCard(
          child: Row(
            children: [
              Expanded(
                child: _NightSlot(
                  label: 'منتصف الليل',
                  time: sunnah.middleOfTheNight,
                  icon: Icons.bedtime_rounded,
                ),
              ),
              Container(width: 1, height: 46, color: c.outline),
              Expanded(
                child: _NightSlot(
                  label: 'الثلث الأخير',
                  time: sunnah.lastThirdOfTheNight,
                  icon: Icons.auto_awesome_rounded,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _NightSlot extends StatelessWidget {
  const _NightSlot({
    required this.label,
    required this.time,
    required this.icon,
  });

  final String label;
  final DateTime time;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Column(
      children: [
        Icon(icon, size: 20, color: c.gold),
        Gap.h8,
        Text(label, style: AppFonts.ui(size: 12, color: c.inkMuted)),
        const SizedBox(height: 2),
        Text(
          Ar.time(time),
          style: AppFonts.ui(size: 16, weight: FontWeight.w800, color: c.ink),
        ),
      ],
    );
  }
}
