import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_typography.dart';
import '../../core/ui/app_card.dart';
import '../../core/ui/islamic_patterns.dart';
import '../../state/tasbih_controller.dart';

/// The digital tasbih: one big target, everything else out of the way.
class TasbihScreen extends StatefulWidget {
  const TasbihScreen({super.key});

  @override
  State<TasbihScreen> createState() => _TasbihScreenState();
}

class _TasbihScreenState extends State<TasbihScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 260),
    lowerBound: 0,
    upperBound: 1,
  );

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  void _tap() {
    context.read<TasbihController>().increment();
    _pulse.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final tasbih = context.watch<TasbihController>();

    return Scaffold(
      backgroundColor: c.background,
      body: Column(
        children: [
          _Header(
            lifetime: tasbih.lifetime,
            onReset: context.read<TasbihController>().reset,
            onTarget: _pickTarget,
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                Gap.lg,
                Gap.lg,
                Gap.lg,
                Gap.xl,
              ),
              child: Column(
                children: [
                  _PresetStrip(
                    selected: tasbih.presetIndex,
                    onSelect: context.read<TasbihController>().selectPreset,
                  ),
                  Gap.h24,
                  Text(
                    tasbih.preset.text,
                    textAlign: TextAlign.center,
                    style: AppFonts.display(
                      size: 28,
                      weight: FontWeight.w700,
                      color: c.ink,
                      height: 1.8,
                    ),
                  ),
                  if (tasbih.preset.virtue.isNotEmpty) ...[
                    Gap.h8,
                    Text(
                      tasbih.preset.virtue,
                      textAlign: TextAlign.center,
                      style: AppFonts.ui(
                        size: 12.5,
                        color: c.inkFaint,
                        height: 1.7,
                      ),
                    ),
                  ],
                  const Spacer(),
                  _CounterButton(
                    count: tasbih.count,
                    target: tasbih.target,
                    progress: tasbih.progress,
                    rounds: tasbih.rounds,
                    pulse: _pulse,
                    onTap: _tap,
                  ),
                  const Spacer(),
                  Text(
                    'اضغط في أي مكان داخل الدائرة',
                    style: AppFonts.ui(size: 12, color: c.inkFaint),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickTarget() async {
    final controller = context.read<TasbihController>();
    final target = await showModalBottomSheet<int>(
      context: context,
      builder: (context) {
        final c = context.c;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(Gap.lg, 0, Gap.lg, Gap.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'اختر العدد المستهدف',
                  style: AppFonts.ui(
                    size: 16,
                    weight: FontWeight.w800,
                    color: c.ink,
                  ),
                ),
                Gap.h16,
                Wrap(
                  spacing: Gap.sm,
                  runSpacing: Gap.sm,
                  alignment: WrapAlignment.center,
                  children: [
                    for (final value in const [
                      7,
                      10,
                      33,
                      34,
                      66,
                      99,
                      100,
                      500,
                      1000,
                    ])
                      Pressable(
                        onTap: () => Navigator.pop(context, value),
                        child: Pill(
                          label: '$value',
                          color: c.primary,
                          background: c.primarySoft,
                        ),
                      ),
                  ],
                ),
                Gap.h16,
              ],
            ),
          ),
        );
      },
    );
    if (target != null) controller.setTarget(target);
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.lifetime,
    required this.onReset,
    required this.onTarget,
  });

  final int lifetime;
  final VoidCallback onReset;
  final VoidCallback onTarget;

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
          child: Column(
            children: [
              Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: const Icon(Icons.arrow_back_rounded),
                    color: Colors.white,
                  ),
                  Expanded(
                    child: Text(
                      'المسبحة',
                      textAlign: TextAlign.center,
                      style: AppFonts.ui(
                        size: 17,
                        weight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: onTarget,
                    icon: const Icon(Icons.flag_outlined),
                    color: Colors.white,
                    tooltip: 'العدد المستهدف',
                  ),
                  IconButton(
                    onPressed: onReset,
                    icon: const Icon(Icons.refresh_rounded),
                    color: Colors.white,
                    tooltip: 'تصفير العداد',
                  ),
                ],
              ),
              Pill(
                label: 'إجمالي تسبيحك: $lifetime',
                icon: Icons.all_inclusive_rounded,
                color: Colors.white,
                background: Colors.white.withValues(alpha: 0.16),
              ),
              Gap.h8,
            ],
          ),
        ),
      ),
    );
  }
}

class _PresetStrip extends StatelessWidget {
  const _PresetStrip({required this.selected, required this.onSelect});

  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return SizedBox(
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: TasbihPreset.all.length,
        separatorBuilder: (_, __) => Gap.w8,
        itemBuilder: (context, index) {
          final active = index == selected;
          return GestureDetector(
            onTap: () => onSelect(index),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: Gap.lg),
              decoration: BoxDecoration(
                color: active ? c.primary : c.surface,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: active ? c.primary : c.outline),
              ),
              child: Text(
                TasbihPreset.all[index].text,
                style: AppFonts.ui(
                  size: 13,
                  weight: FontWeight.w700,
                  color: active ? c.onPrimary : c.inkMuted,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// The tap target: a ring that fills across the current round.
class _CounterButton extends StatelessWidget {
  const _CounterButton({
    required this.count,
    required this.target,
    required this.progress,
    required this.rounds,
    required this.pulse,
    required this.onTap,
  });

  final int count;
  final int target;
  final double progress;
  final int rounds;
  final Animation<double> pulse;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 264,
        height: 264,
        child: AnimatedBuilder(
          animation: pulse,
          builder: (context, child) {
            // A single expanding halo per tap, rather than a rebuild-heavy
            // ripple stack.
            return Stack(
              alignment: Alignment.center,
              children: [
                Transform.scale(
                  scale: 1 + pulse.value * 0.14,
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: c.primary.withValues(
                        alpha: 0.16 * (1 - pulse.value),
                      ),
                    ),
                  ),
                ),
                child!,
              ],
            );
          },
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: const Size.square(264),
                painter: _TasbihRingPainter(
                  progress: progress,
                  track: c.surfaceAlt,
                  arc: c.primary,
                  ticks: c.outline,
                ),
              ),
              Container(
                width: 186,
                height: 186,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: c.surface,
                  border: Border.all(color: c.outline),
                  boxShadow: [
                    BoxShadow(
                      color: c.shadow,
                      blurRadius: 24,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '${count % target == 0 && count > 0 ? target : count % target}',
                      style: AppFonts.ui(
                        size: 62,
                        weight: FontWeight.w800,
                        color: c.ink,
                        height: 1.1,
                      ),
                    ),
                    Text(
                      'من $target',
                      style: AppFonts.ui(size: 13, color: c.inkFaint),
                    ),
                    if (rounds > 0) ...[
                      Gap.h8,
                      Pill(
                        label: 'أتممت $rounds',
                        icon: Icons.check_circle_rounded,
                        color: c.primary,
                        background: c.primarySoft,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TasbihRingPainter extends CustomPainter {
  const _TasbihRingPainter({
    required this.progress,
    required this.track,
    required this.arc,
    required this.ticks,
  });

  final double progress;
  final Color track;
  final Color arc;
  final Color ticks;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 12.0;
    final rect = (Offset.zero & size).deflate(stroke / 2 + 2);
    final center = rect.center;
    final radius = rect.width / 2;

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..color = track,
    );

    canvas.drawArc(
      rect,
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round
        ..color = arc,
    );

    // Bead marks around the outside, so the ring reads as a misbaha.
    for (var i = 0; i < 33; i++) {
      final angle = -math.pi / 2 + i * 2 * math.pi / 33;
      final at =
          center +
          Offset(math.cos(angle), math.sin(angle)) * (radius + stroke / 2 + 4);
      canvas.drawCircle(at, 1.6, Paint()..color = ticks);
    }
  }

  @override
  bool shouldRepaint(_TasbihRingPainter old) =>
      old.progress != progress || old.arc != arc || old.track != track;
}
