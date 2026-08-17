import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/ui/app_card.dart';
import '../../../services/notifications_services.dart';
import '../../../state/prayer_controller.dart';
import '../../../state/settings_controller.dart';

/// In-app offer to turn on reminders, shown instead of firing the system
/// permission dialog at a user who has not seen the app yet.
///
/// Android only ever shows the real dialog once — spending it on a cold first
/// launch is how apps end up permanently unable to remind anyone.
class NotificationPrompt extends StatefulWidget {
  const NotificationPrompt({super.key});

  @override
  State<NotificationPrompt> createState() => _NotificationPromptState();
}

class _NotificationPromptState extends State<NotificationPrompt> {
  late Future<bool> _allowed = NotificationService.isAllowed();

  Future<void> _enable() async {
    final settings = context.read<SettingsController>();
    final prayer = context.read<PrayerController>();

    final granted = await NotificationService.ensurePermission();
    if (!mounted) return;

    settings.dismissNotificationPrompt();
    if (!granted) return;

    settings.setNotificationsEnabled(true);
    await NotificationService.syncAthkarReminders(
      enabled: true,
      intervalMinutes: settings.notificationInterval,
    );
    await NotificationService.syncPrayerReminders(
      enabled: true,
      schedule: prayer.schedule,
    );
    if (mounted) {
      setState(() => _allowed = Future.value(true));
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final settings = context.watch<SettingsController>();
    if (settings.notificationPromptDismissed) return const SizedBox.shrink();

    return FutureBuilder<bool>(
      future: _allowed,
      builder: (context, snapshot) {
        // Say nothing until we know, and nothing at all once granted.
        if (!snapshot.hasData || snapshot.data == true) {
          return const SizedBox.shrink();
        }

        return Padding(
          padding: const EdgeInsets.only(bottom: Gap.xl),
          child: AppCard(
            color: c.primarySoft,
            border: Border.all(color: c.primary.withValues(alpha: 0.35)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.notifications_active_rounded,
                      size: 20,
                      color: c.primary,
                    ),
                    Gap.w8,
                    Expanded(
                      child: Text(
                        'نذكّرك بالصلاة والأذكار؟',
                        style: AppFonts.ui(
                          size: 15,
                          weight: FontWeight.w800,
                          color: c.ink,
                        ),
                      ),
                    ),
                  ],
                ),
                Gap.h8,
                Text(
                  'تنبيه عند دخول وقت كل صلاة، وذكر يصلك بين الحين والآخر. '
                  'يمكنك إيقافه في أي وقت من الإعدادات.',
                  style: AppFonts.ui(
                    size: 12.5,
                    color: c.inkMuted,
                    height: 1.7,
                  ),
                ),
                Gap.h12,
                Row(
                  children: [
                    Expanded(
                      child: FilledButton(
                        onPressed: _enable,
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(0, 44),
                        ),
                        child: const Text('فعّل التذكير'),
                      ),
                    ),
                    Gap.w8,
                    TextButton(
                      onPressed: context
                          .read<SettingsController>()
                          .dismissNotificationPrompt,
                      child: const Text('ليس الآن'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
