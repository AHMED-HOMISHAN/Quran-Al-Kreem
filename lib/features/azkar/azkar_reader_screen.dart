import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_typography.dart';
import '../../core/ui/islamic_patterns.dart';
import '../../core/ui/layout.dart';
import '../../data/models/azkar.dart';
import '../../data/repositories/azkar_repository.dart';

/// Reads one category of azkar as a deck of cards.
///
/// Tapping a card counts one repetition; when the prescribed count is
/// complete the deck advances on its own, so the whole session can be done
/// one-handed without ever looking for a button.
class AzkarReaderScreen extends StatefulWidget {
  const AzkarReaderScreen({super.key, required this.category});

  final AzkarCategory category;

  @override
  State<AzkarReaderScreen> createState() => _AzkarReaderScreenState();
}

class _AzkarReaderScreenState extends State<AzkarReaderScreen> {
  final PageController _pages = PageController();

  List<Dhikr>? _azkar;

  /// Taps recorded per card index.
  final Map<int, int> _done = {};

  int _current = 0;

  @override
  void initState() {
    super.initState();
    AzkarRepository.instance.category(widget.category.key).then((azkar) {
      if (mounted) setState(() => _azkar = azkar);
    });
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  int _remaining(int index, Dhikr dhikr) =>
      (dhikr.repeat - (_done[index] ?? 0)).clamp(0, dhikr.repeat);

  void _count(int index, Dhikr dhikr) {
    final done = (_done[index] ?? 0) + 1;
    setState(() => _done[index] = done);

    if (done < dhikr.repeat) {
      HapticFeedback.selectionClick();
      return;
    }

    HapticFeedback.mediumImpact();
    final isLast = index == _azkar!.length - 1;
    if (isLast) return;
    // Give the completed state a beat to register before moving on.
    Future.delayed(const Duration(milliseconds: 320), () {
      if (!mounted || !_pages.hasClients) return;
      _pages.nextPage(
        duration: const Duration(milliseconds: 380),
        curve: Curves.easeOutCubic,
      );
    });
  }

  void _resetAll() {
    setState(_done.clear);
    HapticFeedback.lightImpact();
  }

  double get _overallProgress {
    final azkar = _azkar;
    if (azkar == null || azkar.isEmpty) return 0;
    final completed = List.generate(
      azkar.length,
      (i) => i,
    ).where((i) => (_done[i] ?? 0) >= azkar[i].repeat).length;
    return completed / azkar.length;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final azkar = _azkar;

    return Scaffold(
      backgroundColor: c.background,
      body: Column(
        children: [
          _Header(
            title: widget.category.title,
            position: azkar == null ? '' : '${_current + 1} / ${azkar.length}',
            progress: _overallProgress,
            onReset: _resetAll,
          ),
          Expanded(
            child: azkar == null
                ? Center(child: CircularProgressIndicator(color: c.primary))
                : azkar.isEmpty
                ? const EmptyState(
                    icon: Icons.inbox_rounded,
                    title: 'لا توجد أذكار في هذا القسم',
                  )
                : PageView.builder(
                    controller: _pages,
                    onPageChanged: (i) => setState(() => _current = i),
                    itemCount: azkar.length,
                    itemBuilder: (context, index) => _DhikrCard(
                      dhikr: azkar[index],
                      remaining: _remaining(index, azkar[index]),
                      onTap: () => _count(index, azkar[index]),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.title,
    required this.position,
    required this.progress,
    required this.onReset,
  });

  final String title;
  final String position;
  final double progress;
  final VoidCallback onReset;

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
                    child: Column(
                      children: [
                        Text(
                          title,
                          style: AppFonts.ui(
                            size: 17,
                            weight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          position,
                          style: AppFonts.ui(
                            size: 12,
                            color: Colors.white.withValues(alpha: 0.72),
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: onReset,
                    icon: const Icon(Icons.refresh_rounded),
                    color: Colors.white,
                    tooltip: 'إعادة العدّ',
                  ),
                ],
              ),
              Gap.h8,
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: Gap.md),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 6,
                    backgroundColor: Colors.white.withValues(alpha: 0.2),
                    valueColor: AlwaysStoppedAnimation(c.gold),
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

class _DhikrCard extends StatelessWidget {
  const _DhikrCard({
    required this.dhikr,
    required this.remaining,
    required this.onTap,
  });

  final Dhikr dhikr;
  final int remaining;
  final VoidCallback onTap;

  bool get _completed => remaining == 0;

  @override
  Widget build(BuildContext context) {
    final c = context.c;

    return GestureDetector(
      onTap: _completed ? null : onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(Gap.lg, Gap.lg, Gap.lg, Gap.xl),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 280),
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: Radii.allXl,
            border: Border.all(
              color: _completed ? c.primary : c.outline,
              width: _completed ? 2 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: c.shadow,
                blurRadius: 22,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            children: [
              // SliverFillRemaining rather than a plain scroll view: short
              // azkar sit centred in the card, long ones scroll.
              Expanded(
                child: CustomScrollView(
                  slivers: [
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(
                        Gap.xl,
                        Gap.xl,
                        Gap.xl,
                        0,
                      ),
                      sliver: SliverFillRemaining(
                        hasScrollBody: false,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              dhikr.content,
                              textAlign: TextAlign.center,
                              style: AppFonts.display(
                                size: 22,
                                color: c.ink,
                                height: 2.1,
                              ),
                            ),
                            if (dhikr.description.isNotEmpty) ...[
                              Gap.h24,
                              ArabesqueDivider(color: c.outline),
                              Gap.h16,
                              Text(
                                dhikr.description,
                                textAlign: TextAlign.center,
                                style: AppFonts.ui(
                                  size: 13.5,
                                  color: c.inkMuted,
                                  height: 1.9,
                                ),
                              ),
                            ],
                            if (dhikr.reference.isNotEmpty) ...[
                              Gap.h12,
                              Text(
                                dhikr.reference,
                                textAlign: TextAlign.center,
                                style: AppFonts.ui(
                                  size: 11.5,
                                  color: c.inkFaint,
                                ),
                              ),
                            ],
                            Gap.h24,
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.all(Gap.lg),
                decoration: BoxDecoration(
                  color: c.surfaceAlt,
                  borderRadius: const BorderRadius.vertical(bottom: Radii.xl),
                ),
                child: Row(
                  children: [
                    _CardAction(
                      icon: Icons.copy_rounded,
                      tooltip: 'نسخ',
                      onTap: () {
                        Clipboard.setData(ClipboardData(text: dhikr.content));
                        ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(
                            const SnackBar(content: Text('تم نسخ الذكر')),
                          );
                      },
                    ),
                    Gap.w8,
                    _CardAction(
                      icon: Icons.ios_share_rounded,
                      tooltip: 'مشاركة',
                      onTap: () => SharePlus.instance.share(
                        ShareParams(text: dhikr.content),
                      ),
                    ),
                    const Spacer(),
                    _Counter(
                      remaining: remaining,
                      total: dhikr.repeat,
                      completed: _completed,
                    ),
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

class _CardAction extends StatelessWidget {
  const _CardAction({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Tooltip(
      message: tooltip,
      child: Material(
        color: c.surface,
        shape: const CircleBorder(),
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Icon(icon, size: 19, color: c.primary),
          ),
        ),
      ),
    );
  }
}

/// Remaining repetitions — the tap target's feedback.
class _Counter extends StatelessWidget {
  const _Counter({
    required this.remaining,
    required this.total,
    required this.completed,
  });

  final int remaining;
  final int total;
  final bool completed;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 240),
      padding: const EdgeInsets.symmetric(horizontal: Gap.lg, vertical: 10),
      decoration: BoxDecoration(
        color: completed ? c.primary : c.surface,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: completed ? c.primary : c.outline),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            completed ? Icons.check_rounded : Icons.touch_app_rounded,
            size: 18,
            color: completed ? c.onPrimary : c.primary,
          ),
          Gap.w8,
          Text(
            completed ? 'تمّت' : 'اضغط · $remaining من $total',
            style: AppFonts.ui(
              size: 13,
              weight: FontWeight.w800,
              color: completed ? c.onPrimary : c.ink,
            ),
          ),
        ],
      ),
    );
  }
}
