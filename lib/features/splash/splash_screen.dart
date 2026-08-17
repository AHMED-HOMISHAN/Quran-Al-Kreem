import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_typography.dart';
import '../../core/ui/islamic_patterns.dart';
import '../../services/notifications_services.dart';
import '../../state/prayer_controller.dart';
import '../../state/settings_controller.dart';
import '../shell/home_shell.dart';

/// Animated opening screen. Also the place where notifications are re-synced,
/// so the OS queue is refreshed on every launch.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  )..forward();

  Timer? _navigationTimer;

  late final Animation<double> _logo = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0, 0.55, curve: Curves.easeOutBack),
  );

  late final Animation<double> _title = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0.30, 0.75, curve: Curves.easeOut),
  );

  late final Animation<double> _footer = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0.55, 1, curve: Curves.easeOut),
  );

  @override
  void initState() {
    super.initState();
    _navigationTimer = Timer(const Duration(milliseconds: 2100), _goHome);
    WidgetsBinding.instance.addPostFrameCallback((_) => _syncNotifications());
  }

  Future<void> _syncNotifications() async {
    final settings = context.read<SettingsController>();
    final prayer = context.read<PrayerController>();

    // Deliberately does not *request* permission: that is offered in-app from
    // the home screen once the user has seen what the app is. Here we only
    // refresh the OS queue for users who already granted it.
    await NotificationService.syncAthkarReminders(
      enabled: settings.notificationsEnabled,
      intervalMinutes: settings.notificationInterval,
    );
    await NotificationService.syncPrayerReminders(
      enabled: settings.notificationsEnabled,
      schedule: prayer.schedule,
    );
  }

  void _goHome() {
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 550),
        pageBuilder: (_, animation, __) =>
            FadeTransition(opacity: animation, child: const HomeShell()),
      ),
    );
  }

  @override
  void dispose() {
    _navigationTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Scaffold(
      backgroundColor: c.heroBottom,
      body: HeroSurface(
        gradient: [c.heroTop, c.heroBottom],
        patternOpacity: 0.13,
        cell: 72,
        child: SafeArea(
          child: Column(
            children: [
              const Spacer(flex: 3),
              ScaleTransition(
                scale: _logo,
                child: FadeTransition(opacity: _logo, child: _Emblem()),
              ),
              Gap.h32,
              FadeTransition(
                opacity: _title,
                child: SlideTransition(
                  position: Tween(
                    begin: const Offset(0, 0.35),
                    end: Offset.zero,
                  ).animate(_title),
                  child: Column(
                    children: [
                      Text(
                        'آيات',
                        style: AppFonts.display(
                          size: 46,
                          weight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      Gap.h4,
                      Text(
                        'القرآن الكريم · أذكار · مواقيت',
                        style: AppFonts.ui(
                          size: 13,
                          color: Colors.white.withValues(alpha: 0.75),
                          letterSpacing: 0.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Spacer(flex: 2),
              FadeTransition(
                opacity: _footer,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 64),
                  child: ArabesqueDivider(
                    color: c.gold.withValues(alpha: 0.7),
                    starSize: 12,
                  ),
                ),
              ),
              Gap.h16,
              FadeTransition(
                opacity: _footer,
                child: Text(
                  'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
                  style: AppFonts.display(size: 20, color: c.gold),
                ),
              ),
              const Spacer(),
              FadeTransition(
                opacity: _footer,
                child: Text(
                  'AHMED SAMEER',
                  style: AppFonts.ui(
                    size: 11,
                    color: Colors.white.withValues(alpha: 0.45),
                    letterSpacing: 3,
                  ),
                ),
              ),
              Gap.h24,
            ],
          ),
        ),
      ),
    );
  }
}

/// The logo inside a haloed disc, framed by a hairline star ring.
class _Emblem extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return SizedBox(
      width: 190,
      height: 190,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [c.gold.withValues(alpha: 0.28), Colors.transparent],
              ),
            ),
          ),
          RubElHizb(color: c.gold.withValues(alpha: 0.22), size: 178),
          Container(
            width: 132,
            height: 132,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: 0.08),
              border: Border.all(color: c.gold.withValues(alpha: 0.5)),
            ),
            padding: const EdgeInsets.all(26),
            child: SvgPicture.asset(
              'assets/svgs/splash.svg',
              colorFilter: const ColorFilter.mode(
                Colors.white,
                BlendMode.srcIn,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
