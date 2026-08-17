import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_typography.dart';
import '../../core/ui/app_card.dart';
import '../../core/ui/islamic_patterns.dart';
import '../../core/ui/layout.dart';
import '../../data/models/azkar.dart';
import '../../data/repositories/azkar_repository.dart';
import 'azkar_reader_screen.dart';

/// Entry point for azkar and du'a — categories, grouped by family.
class AzkarHomeScreen extends StatelessWidget {
  const AzkarHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Scaffold(
      backgroundColor: c.background,
      body: ListView(
        padding: const EdgeInsets.only(bottom: 110),
        children: [
          const _AzkarHeader(),
          Padding(
            padding: const EdgeInsets.fromLTRB(Gap.lg, Gap.xl, Gap.lg, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SectionTitle(title: 'الأذكار', icon: Icons.spa_rounded),
                _CategoryGrid(categories: AzkarCategory.of(AzkarFamily.athkar)),
                Gap.h24,
                const SectionTitle(
                  title: 'الأدعية',
                  icon: Icons.volunteer_activism_rounded,
                ),
                _CategoryGrid(categories: AzkarCategory.of(AzkarFamily.dua)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AzkarHeader extends StatelessWidget {
  const _AzkarHeader();

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return HeroSurface(
      gradient: c.heroGradient,
      borderRadius: const BorderRadius.vertical(bottom: Radii.xl),
      cell: 52,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(Gap.lg, Gap.lg, Gap.lg, Gap.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'حصن المسلم',
                style: AppFonts.display(
                  size: 28,
                  weight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              Gap.h4,
              Text(
                'وَاذْكُر رَّبَّكَ فِي نَفْسِكَ تَضَرُّعًا وَخِيفَةً',
                style: AppFonts.display(size: 15, color: c.gold),
              ),
              Gap.h16,
              FutureBuilder<int>(
                future: AzkarRepository.instance.totalCount(),
                builder: (context, snapshot) {
                  final total = snapshot.data;
                  return Row(
                    children: [
                      Pill(
                        label: total == null ? '…' : '$total ذكرًا ودعاء',
                        icon: Icons.auto_stories_rounded,
                        color: Colors.white,
                        background: Colors.white.withValues(alpha: 0.16),
                      ),
                      Gap.w8,
                      Pill(
                        label: '${AzkarCategory.all.length} أقسام',
                        icon: Icons.category_rounded,
                        color: Colors.white,
                        background: Colors.white.withValues(alpha: 0.16),
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryGrid extends StatelessWidget {
  const _CategoryGrid({required this.categories});

  final List<AzkarCategory> categories;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      // A nested BoxScrollView would otherwise inherit the screen's safe-area
      // insets as padding.
      padding: EdgeInsets.zero,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: Gap.md,
        crossAxisSpacing: Gap.md,
        childAspectRatio: 1.35,
      ),
      itemCount: categories.length,
      itemBuilder: (context, index) =>
          _CategoryCard(category: categories[index]),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({required this.category});

  final AzkarCategory category;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Pressable(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => AzkarReaderScreen(category: category),
        ),
      ),
      child: AppCard(
        padding: const EdgeInsets.all(Gap.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: c.primarySoft,
                    borderRadius: Radii.allSm,
                  ),
                  child: Icon(category.icon, color: c.primary, size: 21),
                ),
                const Spacer(),
                FutureBuilder<List<Dhikr>>(
                  future: AzkarRepository.instance.category(category.key),
                  builder: (context, snapshot) => Text(
                    snapshot.hasData ? '${snapshot.data!.length}' : '',
                    style: AppFonts.ui(
                      size: 20,
                      weight: FontWeight.w800,
                      color: c.outline,
                    ),
                  ),
                ),
              ],
            ),
            const Spacer(),
            Text(
              category.title,
              style: AppFonts.ui(
                size: 15,
                weight: FontWeight.w800,
                color: c.ink,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              category.subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppFonts.ui(size: 11.5, color: c.inkFaint),
            ),
          ],
        ),
      ),
    );
  }
}
