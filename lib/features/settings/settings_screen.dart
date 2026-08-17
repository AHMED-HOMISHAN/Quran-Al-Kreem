import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_typography.dart';
import '../../core/ui/app_card.dart';
import '../../core/ui/islamic_patterns.dart';
import '../../core/ui/layout.dart';
import '../../core/utils/arabic.dart';
import '../../services/notifications_services.dart';
import '../../state/prayer_controller.dart';
import '../../state/settings_controller.dart';
import '../../state/tasbih_controller.dart';
import '../prayer/city_picker_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final settings = context.watch<SettingsController>();
    final tasbih = context.watch<TasbihController>();

    return Scaffold(
      backgroundColor: c.background,
      body: Column(
        children: [
          const _Header(),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                Gap.lg,
                Gap.lg,
                Gap.lg,
                Gap.xxl,
              ),
              children: [
                const SectionTitle(
                  title: 'المظهر',
                  icon: Icons.palette_outlined,
                ),
                AppCard(
                  child: Column(
                    children: [
                      _Row(
                        icon: Icons.brightness_6_rounded,
                        title: 'وضع العرض',
                        trailing: Text(
                          switch (settings.themeMode) {
                            ThemeMode.light => 'فاتح',
                            ThemeMode.dark => 'داكن',
                            ThemeMode.system => 'حسب النظام',
                          },
                          style: AppFonts.ui(
                            size: 13,
                            weight: FontWeight.w700,
                            color: c.primary,
                          ),
                        ),
                        onTap: context
                            .read<SettingsController>()
                            .cycleThemeMode,
                      ),
                      _Divider(),
                      _Row(
                        icon: Icons.font_download_outlined,
                        title: 'خط المصحف',
                        trailing: Text(
                          settings.quranFont.label,
                          style: AppFonts.ui(
                            size: 13,
                            weight: FontWeight.w700,
                            color: c.primary,
                          ),
                        ),
                        onTap: () {
                          final next = settings.quranFont == QuranFont.uthmani
                              ? QuranFont.amiri
                              : QuranFont.uthmani;
                          context.read<SettingsController>().setQuranFont(next);
                        },
                      ),
                      _Divider(),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: Gap.md,
                          vertical: Gap.sm,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.format_size_rounded,
                              size: 20,
                              color: c.inkMuted,
                            ),
                            Gap.w12,
                            Text(
                              'حجم خط المصحف',
                              style: AppFonts.ui(
                                size: 14.5,
                                weight: FontWeight.w600,
                                color: c.ink,
                              ),
                            ),
                            Expanded(
                              child: Slider(
                                value: settings.quranFontSize,
                                min: SettingsController.minFontSize,
                                max: SettingsController.maxFontSize,
                                onChanged: context
                                    .read<SettingsController>()
                                    .setQuranFontSize,
                              ),
                            ),
                            Text(
                              '${settings.quranFontSize.round()}',
                              style: AppFonts.ui(
                                size: 13,
                                weight: FontWeight.w700,
                                color: c.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Gap.h24,
                const SectionTitle(
                  title: 'مواقيت الصلاة',
                  icon: Icons.mosque_outlined,
                ),
                AppCard(
                  child: Column(
                    children: [
                      _Row(
                        icon: Icons.place_outlined,
                        title: 'المدينة',
                        subtitle: settings.city.label,
                        trailing: Icon(
                          Icons.chevron_right_rounded,
                          color: c.inkFaint,
                        ),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const CityPickerScreen(),
                          ),
                        ),
                      ),
                      _Divider(),
                      _SwitchRow(
                        icon: Icons.schedule_rounded,
                        title: 'حساب العصر على المذهب الحنفي',
                        subtitle: 'يؤخّر وقت العصر عن الجمهور',
                        value: settings.hanafiAsr,
                        onChanged: (value) {
                          context.read<SettingsController>().setHanafiAsr(
                            value,
                          );
                          _resyncPrayerAlerts(context);
                        },
                      ),
                      _Divider(),
                      Padding(
                        padding: const EdgeInsets.all(Gap.md),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.calendar_month_outlined,
                                  size: 20,
                                  color: c.inkMuted,
                                ),
                                Gap.w12,
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'تعديل التاريخ الهجري',
                                        style: AppFonts.ui(
                                          size: 14.5,
                                          weight: FontWeight.w600,
                                          color: c.ink,
                                        ),
                                      ),
                                      Text(
                                        'وافِق التاريخ مع رؤية الهلال في بلدك',
                                        style: AppFonts.ui(
                                          size: 11.5,
                                          color: c.inkFaint,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            Gap.h12,
                            Wrap(
                              spacing: Gap.sm,
                              children: [
                                for (final days in const [-2, -1, 0, 1, 2])
                                  Pressable(
                                    onTap: () => context
                                        .read<SettingsController>()
                                        .setHijriOffset(days),
                                    child: Pill(
                                      label: days == 0
                                          ? 'بدون'
                                          : '${days > 0 ? '+' : '−'}${days.abs()}',
                                      color: days == settings.hijriOffset
                                          ? c.onPrimary
                                          : c.inkMuted,
                                      background: days == settings.hijriOffset
                                          ? c.primary
                                          : c.surfaceAlt,
                                    ),
                                  ),
                              ],
                            ),
                            Gap.h8,
                            Text(
                              Ar.hijriDate(offsetDays: settings.hijriOffset),
                              style: AppFonts.ui(
                                size: 12.5,
                                weight: FontWeight.w700,
                                color: c.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Gap.h24,
                const SectionTitle(
                  title: 'التنبيهات',
                  icon: Icons.notifications_outlined,
                ),
                AppCard(
                  child: Column(
                    children: [
                      _SwitchRow(
                        icon: Icons.notifications_active_outlined,
                        title: 'تذكير بالأذكار ومواقيت الصلاة',
                        subtitle: settings.notificationsEnabled
                            ? 'مفعّل — كل ${settings.notificationInterval} دقيقة'
                            : 'موقوف',
                        value: settings.notificationsEnabled,
                        onChanged: (value) async {
                          final controller = context.read<SettingsController>();
                          if (value) {
                            await NotificationService.ensurePermission();
                          }
                          controller.setNotificationsEnabled(value);
                          if (context.mounted) _resyncAll(context);
                        },
                      ),
                      if (settings.notificationsEnabled) ...[
                        _Divider(),
                        Padding(
                          padding: const EdgeInsets.all(Gap.md),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'كل كم دقيقة يصلك ذكر؟',
                                style: AppFonts.ui(
                                  size: 13,
                                  weight: FontWeight.w600,
                                  color: c.inkMuted,
                                ),
                              ),
                              Gap.h12,
                              Wrap(
                                spacing: Gap.sm,
                                children: [
                                  for (final minutes in const [
                                    15,
                                    30,
                                    60,
                                    120,
                                    180,
                                  ])
                                    Pressable(
                                      onTap: () {
                                        context
                                            .read<SettingsController>()
                                            .setNotificationInterval(minutes);
                                        _resyncAll(context);
                                      },
                                      child: Pill(
                                        label: '$minutes د',
                                        color:
                                            minutes ==
                                                settings.notificationInterval
                                            ? c.onPrimary
                                            : c.inkMuted,
                                        background:
                                            minutes ==
                                                settings.notificationInterval
                                            ? c.primary
                                            : c.surfaceAlt,
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Gap.h24,
                const SectionTitle(
                  title: 'القراءة والمسبحة',
                  icon: Icons.tune_rounded,
                ),
                AppCard(
                  child: Column(
                    children: [
                      _SwitchRow(
                        icon: Icons.lightbulb_outline_rounded,
                        title: 'إبقاء الشاشة مضاءة أثناء القراءة',
                        value: settings.keepScreenOn,
                        onChanged: context
                            .read<SettingsController>()
                            .setKeepScreenOn,
                      ),
                      _Divider(),
                      _SwitchRow(
                        icon: Icons.vibration_rounded,
                        title: 'اهتزاز عند التسبيح',
                        value: tasbih.haptics,
                        onChanged: context.read<TasbihController>().setHaptics,
                      ),
                    ],
                  ),
                ),
                Gap.h24,
                Center(
                  child: Text(
                    'كل البيانات محفوظة على جهازك، ولا يحتاج التطبيق إلى إنترنت.',
                    textAlign: TextAlign.center,
                    style: AppFonts.ui(
                      size: 11.5,
                      color: c.inkFaint,
                      height: 1.8,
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

  static void _resyncAll(BuildContext context) {
    final settings = context.read<SettingsController>();
    NotificationService.syncAthkarReminders(
      enabled: settings.notificationsEnabled,
      intervalMinutes: settings.notificationInterval,
    );
    _resyncPrayerAlerts(context);
  }

  static void _resyncPrayerAlerts(BuildContext context) {
    final settings = context.read<SettingsController>();
    NotificationService.syncPrayerReminders(
      enabled: settings.notificationsEnabled,
      schedule: context.read<PrayerController>().schedule,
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
      cell: 42,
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
                child: Text(
                  'الإعدادات',
                  textAlign: TextAlign.center,
                  style: AppFonts.ui(
                    size: 17,
                    weight: FontWeight.w800,
                    color: Colors.white,
                  ),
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

class _Row extends StatelessWidget {
  const _Row({
    required this.icon,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.trailing,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return InkWell(
      onTap: onTap,
      borderRadius: Radii.allMd,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Gap.md, vertical: 14),
        child: Row(
          children: [
            Icon(icon, size: 20, color: c.inkMuted),
            Gap.w12,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppFonts.ui(
                      size: 14.5,
                      weight: FontWeight.w600,
                      color: c.ink,
                    ),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      style: AppFonts.ui(size: 11.5, color: c.inkFaint),
                    ),
                ],
              ),
            ),
            if (trailing != null) trailing!,
          ],
        ),
      ),
    );
  }
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    required this.icon,
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Gap.md, vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 20, color: c.inkMuted),
          Gap.w12,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppFonts.ui(
                    size: 14.5,
                    weight: FontWeight.w600,
                    color: c.ink,
                  ),
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    style: AppFonts.ui(size: 11.5, color: c.inkFaint),
                  ),
              ],
            ),
          ),
          Switch.adaptive(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      color: context.c.outline.withValues(alpha: 0.7),
      indent: Gap.md,
      endIndent: Gap.md,
    );
  }
}
