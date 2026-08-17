import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/ui/islamic_patterns.dart';
import '../../../core/ui/periodic_builder.dart';
import '../../../core/utils/arabic.dart';
import '../../../state/prayer_controller.dart';

/// The next prayer, its countdown, and how far through the current window we
/// are. Shared by the home screen and the prayer times screen.
class NextPrayerCard extends StatelessWidget {
  const NextPrayerCard({super.key, this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final prayer = context.watch<PrayerController>();

    return GestureDetector(
      onTap: onTap,
      child: HeroSurface(
        gradient: c.heroGradient,
        borderRadius: Radii.allXl,
        patternOpacity: 0.12,
        cell: 46,
        child: Padding(
          padding: const EdgeInsets.all(Gap.lg),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.mosque_rounded, size: 15, color: c.gold),
                        Gap.w4,
                        Text(
                          'الصلاة القادمة',
                          style: AppFonts.ui(
                            size: 12,
                            weight: FontWeight.w600,
                            color: Colors.white.withValues(alpha: 0.8),
                          ),
                        ),
                      ],
                    ),
                    Gap.h4,
                    Text(
                      prayer.nextPrayerLabel,
                      style: AppFonts.display(
                        size: 32,
                        weight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      Ar.time(prayer.nextPrayerTime),
                      style: AppFonts.ui(
                        size: 17,
                        weight: FontWeight.w700,
                        color: c.gold,
                      ),
                    ),
                    Gap.h12,
                    Row(
                      children: [
                        Icon(
                          Icons.place_outlined,
                          size: 14,
                          color: Colors.white.withValues(alpha: 0.7),
                        ),
                        Gap.w4,
                        Flexible(
                          child: Text(
                            prayer.city.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppFonts.ui(
                              size: 12,
                              color: Colors.white.withValues(alpha: 0.7),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // Ticks locally so only the countdown repaints each second.
              PeriodicBuilder(
                builder: (context) => _CountdownRing(
                  progress: prayer.windowProgress,
                  remaining: prayer.untilNext,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CountdownRing extends StatelessWidget {
  const _CountdownRing({required this.progress, required this.remaining});

  final double progress;
  final Duration remaining;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return SizedBox(
      width: 116,
      height: 116,
      child: CustomPaint(
        painter: _RingPainter(
          progress: progress,
          track: Colors.white.withValues(alpha: 0.18),
          arc: c.gold,
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'يتبقّى',
                style: AppFonts.ui(
                  size: 10,
                  color: Colors.white.withValues(alpha: 0.7),
                ),
              ),
              Text(
                Ar.clockDuration(remaining),
                style: AppFonts.ui(
                  size: 17,
                  weight: FontWeight.w800,
                  color: Colors.white,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.progress,
    required this.track,
    required this.arc,
  });

  final double progress;
  final Color track;
  final Color arc;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 7.0;
    final rect = Offset.zero & size;
    final circle = rect.deflate(stroke / 2 + 4);

    final trackPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..color = track;

    final arcPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..color = arc;

    canvas.drawCircle(circle.center, circle.width / 2, trackPaint);
    canvas.drawArc(
      circle,
      -math.pi / 2,
      2 * math.pi * progress.clamp(0.0, 1.0),
      false,
      arcPaint,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.progress != progress || old.arc != arc || old.track != track;
}
