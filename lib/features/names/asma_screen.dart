import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_typography.dart';
import '../../core/ui/app_card.dart';
import '../../core/ui/islamic_patterns.dart';
import '../../core/ui/layout.dart';
import '../../core/utils/arabic.dart';
import '../../data/static/asma_ul_husna.dart';

/// أسماء الله الحسنى, with a short gloss for each.
class AsmaScreen extends StatefulWidget {
  const AsmaScreen({super.key});

  @override
  State<AsmaScreen> createState() => _AsmaScreenState();
}

class _AsmaScreenState extends State<AsmaScreen> {
  final TextEditingController _query = TextEditingController();

  List<({int index, DivineName name})> get _results {
    final term = Ar.normalize(_query.text);
    final all = [
      for (var i = 0; i < kAsmaUlHusna.length; i++)
        (index: i, name: kAsmaUlHusna[i]),
    ];
    if (term.isEmpty) return all;
    return all
        .where(
          (e) =>
              Ar.normalize(e.name.name).contains(term) ||
              Ar.normalize(e.name.meaning).contains(term),
        )
        .toList();
  }

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final results = _results;

    return Scaffold(
      backgroundColor: c.background,
      body: Column(
        children: [
          _Header(controller: _query, onChanged: (_) => setState(() {})),
          Expanded(
            child: results.isEmpty
                ? const EmptyState(
                    icon: Icons.search_off_rounded,
                    title: 'لا يوجد اسم مطابق',
                  )
                : GridView.builder(
                    padding: const EdgeInsets.all(Gap.lg),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: Gap.md,
                          crossAxisSpacing: Gap.md,
                          childAspectRatio: 1.28,
                        ),
                    itemCount: results.length,
                    itemBuilder: (context, i) => _NameCard(
                      number: results[i].index + 1,
                      name: results[i].name,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.controller, required this.onChanged});

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return HeroSurface(
      gradient: c.heroGradient,
      borderRadius: const BorderRadius.vertical(bottom: Radii.xl),
      cell: 48,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(Gap.sm, Gap.sm, Gap.lg, Gap.lg),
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
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'أسماء الله الحسنى',
                          style: AppFonts.display(
                            size: 24,
                            weight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          'وَلِلَّهِ الْأَسْمَاءُ الْحُسْنَىٰ فَادْعُوهُ بِهَا',
                          style: AppFonts.display(size: 13, color: c.gold),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              Gap.h12,
              TextField(
                controller: controller,
                onChanged: onChanged,
                style: AppFonts.ui(size: 15, color: Colors.white),
                cursorColor: c.gold,
                decoration: InputDecoration(
                  hintText: 'ابحث في الأسماء والمعاني…',
                  hintStyle: AppFonts.ui(
                    size: 14,
                    color: Colors.white.withValues(alpha: 0.6),
                  ),
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: Colors.white70,
                    size: 20,
                  ),
                  filled: true,
                  fillColor: Colors.white.withValues(alpha: 0.13),
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(
                    vertical: 14,
                    horizontal: 12,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(999),
                    borderSide: BorderSide.none,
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

class _NameCard extends StatelessWidget {
  const _NameCard({required this.number, required this.name});

  final int number;
  final DivineName name;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Pressable(
      onTap: () => _showDetail(context, number, name),
      child: AppCard(
        padding: const EdgeInsets.all(Gap.md),
        child: Column(
          children: [
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: RubElHizb(
                color: c.goldSoft,
                size: 26,
                child: Text(
                  '$number',
                  style: AppFonts.ui(
                    size: 9.5,
                    weight: FontWeight.w800,
                    color: c.gold,
                  ),
                ),
              ),
            ),
            const Spacer(),
            Text(
              name.name,
              textAlign: TextAlign.center,
              style: AppFonts.display(
                size: 24,
                weight: FontWeight.w700,
                color: c.ink,
              ),
            ),
            const Spacer(),
            Text(
              name.meaning,
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: AppFonts.ui(size: 10.5, color: c.inkFaint, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }

  static void _showDetail(BuildContext context, int number, DivineName name) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        final c = context.c;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(Gap.xl, 0, Gap.xl, Gap.xl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                RubElHizb(
                  color: c.goldSoft,
                  size: 44,
                  child: Text(
                    '$number',
                    style: AppFonts.ui(
                      size: 13,
                      weight: FontWeight.w800,
                      color: c.gold,
                    ),
                  ),
                ),
                Gap.h16,
                Text(
                  name.name,
                  style: AppFonts.display(
                    size: 42,
                    weight: FontWeight.w700,
                    color: c.ink,
                  ),
                ),
                Gap.h16,
                ArabesqueDivider(color: c.gold.withValues(alpha: 0.6)),
                Gap.h16,
                Text(
                  name.meaning,
                  textAlign: TextAlign.center,
                  style: AppFonts.ui(size: 15, color: c.inkMuted, height: 1.9),
                ),
                Gap.h24,
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Clipboard.setData(
                            ClipboardData(
                              text: '${name.name} — ${name.meaning}',
                            ),
                          );
                          Navigator.pop(context);
                        },
                        icon: const Icon(Icons.copy_rounded, size: 18),
                        label: const Text('نسخ'),
                      ),
                    ),
                    Gap.w12,
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () => SharePlus.instance.share(
                          ShareParams(text: '${name.name} — ${name.meaning}'),
                        ),
                        icon: const Icon(Icons.ios_share_rounded, size: 18),
                        label: const Text('مشاركة'),
                      ),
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
