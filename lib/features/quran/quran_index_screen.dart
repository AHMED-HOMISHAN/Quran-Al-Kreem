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
import '../../data/models/surah_info.dart';
import '../../state/bookmarks_controller.dart';
import '../search/search_screen.dart';
import 'reader_screen.dart';

/// Browse the mushaf by surah or by juz.
class QuranIndexScreen extends StatefulWidget {
  const QuranIndexScreen({super.key});

  @override
  State<QuranIndexScreen> createState() => _QuranIndexScreenState();
}

class _QuranIndexScreenState extends State<QuranIndexScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(length: 2, vsync: this);
  final TextEditingController _query = TextEditingController();

  List<SurahInfo> get _filtered {
    final term = Ar.normalize(_query.text);
    if (term.isEmpty) return SurahInfo.all;
    return SurahInfo.all.where((surah) {
      return Ar.normalize(surah.name).contains(term) ||
          surah.latinName.toLowerCase().contains(term) ||
          surah.number.toString() == term;
    }).toList();
  }

  @override
  void dispose() {
    _tabs.dispose();
    _query.dispose();
    super.dispose();
  }

  void _open(int surah, {int? verse}) {
    Navigator.of(
      context,
    ).push(SurahReaderScreen.route(surah, initialVerse: verse));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final results = _filtered;

    return Scaffold(
      body: Column(
        children: [
          _IndexHeader(
            controller: _query,
            onChanged: (_) => setState(() {}),
            onClear: () => setState(_query.clear),
            tabs: _tabs,
          ),
          Expanded(
            child: TabBarView(
              controller: _tabs,
              children: [
                if (results.isEmpty)
                  const EmptyState(
                    icon: Icons.search_off_rounded,
                    title: 'لا توجد سورة بهذا الاسم',
                    message: 'جرّب الاسم بدون تشكيل، أو ابحث برقم السورة.',
                  )
                else
                  ListView.separated(
                    padding: const EdgeInsets.fromLTRB(
                      Gap.lg,
                      Gap.lg,
                      Gap.lg,
                      110,
                    ),
                    itemCount: results.length,
                    separatorBuilder: (_, __) => Gap.h8,
                    itemBuilder: (context, index) => _SurahRow(
                      surah: results[index],
                      onTap: () => _open(results[index].number),
                    ),
                  ),
                ListView.separated(
                  padding: const EdgeInsets.fromLTRB(
                    Gap.lg,
                    Gap.lg,
                    Gap.lg,
                    110,
                  ),
                  itemCount: quran.totalJuzCount,
                  separatorBuilder: (_, __) => Gap.h8,
                  itemBuilder: (context, index) => _JuzRow(
                    juz: index + 1,
                    onTap: (surah, verse) => _open(surah, verse: verse),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: context.watch<BookmarksController>().hasLastRead
          ? _ContinueButton(
              onTap: () {
                final bookmarks = context.read<BookmarksController>();
                _open(bookmarks.lastReadSurah!, verse: bookmarks.lastReadVerse);
              },
            )
          : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.startFloat,
      backgroundColor: c.background,
    );
  }
}

class _IndexHeader extends StatelessWidget {
  const _IndexHeader({
    required this.controller,
    required this.onChanged,
    required this.onClear,
    required this.tabs,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;
  final TabController tabs;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return HeroSurface(
      gradient: c.heroGradient,
      borderRadius: const BorderRadius.vertical(bottom: Radii.xl),
      child: SafeArea(
        bottom: false,
        child: Padding(
          // A little bottom room so the tab indicator is not clipped by the
          // header's rounded corners.
          padding: const EdgeInsets.fromLTRB(Gap.lg, Gap.md, Gap.lg, Gap.sm),
          child: Column(
            children: [
              Row(
                children: [
                  Text(
                    'القرآن الكريم',
                    style: AppFonts.display(
                      size: 26,
                      weight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    tooltip: 'البحث في نص القرآن',
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const SearchScreen()),
                    ),
                    icon: const Icon(Icons.manage_search_rounded),
                    color: Colors.white,
                  ),
                ],
              ),
              Gap.h8,
              TextField(
                controller: controller,
                onChanged: onChanged,
                textInputAction: TextInputAction.search,
                style: AppFonts.ui(size: 15, color: Colors.white),
                cursorColor: c.gold,
                decoration: InputDecoration(
                  hintText: 'ابحث عن سورة…',
                  hintStyle: AppFonts.ui(
                    size: 14,
                    color: Colors.white.withValues(alpha: 0.6),
                  ),
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: Colors.white70,
                    size: 20,
                  ),
                  suffixIcon: controller.text.isEmpty
                      ? null
                      : IconButton(
                          onPressed: onClear,
                          icon: const Icon(
                            Icons.close_rounded,
                            color: Colors.white70,
                            size: 18,
                          ),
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
              TabBar(
                controller: tabs,
                indicatorColor: c.gold,
                indicatorWeight: 3,
                indicatorSize: TabBarIndicatorSize.label,
                dividerColor: Colors.transparent,
                labelColor: Colors.white,
                unselectedLabelColor: Colors.white.withValues(alpha: 0.6),
                labelStyle: AppFonts.ui(size: 14, weight: FontWeight.w700),
                tabs: const [
                  Tab(text: 'السور'),
                  Tab(text: 'الأجزاء'),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SurahRow extends StatelessWidget {
  const _SurahRow({required this.surah, required this.onTap});

  final SurahInfo surah;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Pressable(
      onTap: onTap,
      child: AppCard(
        padding: const EdgeInsets.symmetric(
          horizontal: Gap.md,
          vertical: Gap.md,
        ),
        child: Row(
          children: [
            RubElHizb(
              color: c.primarySoft,
              size: 46,
              child: Text(
                '${surah.number}',
                style: AppFonts.ui(
                  size: 13,
                  weight: FontWeight.w800,
                  color: c.primary,
                ),
              ),
            ),
            Gap.w12,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    surah.name,
                    style: AppFonts.display(
                      size: 20,
                      weight: FontWeight.w700,
                      color: c.ink,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${surah.revelationLabel} • ${surah.verseCount} آية • '
                    'صفحة ${surah.firstPage}',
                    style: AppFonts.ui(size: 11.5, color: c.inkFaint),
                  ),
                ],
              ),
            ),
            Pill(
              label: 'ج ${surah.juz}',
              color: c.primary,
              background: c.primarySoft,
            ),
          ],
        ),
      ),
    );
  }
}

class _JuzRow extends StatelessWidget {
  const _JuzRow({required this.juz, required this.onTap});

  final int juz;
  final void Function(int surah, int verse) onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final content = quran.getSurahAndVersesFromJuz(juz);
    final firstSurah = content.keys.first;
    final firstVerse = content[firstSurah]!.first;
    final names = content.keys
        .take(4)
        .map(quran.getSurahNameArabic)
        .join(' • ');

    return Pressable(
      onTap: () => onTap(firstSurah, firstVerse),
      child: AppCard(
        padding: const EdgeInsets.symmetric(
          horizontal: Gap.md,
          vertical: Gap.md,
        ),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: c.goldSoft,
                borderRadius: Radii.allSm,
              ),
              child: Text(
                '$juz',
                style: AppFonts.ui(
                  size: 16,
                  weight: FontWeight.w800,
                  color: c.gold,
                ),
              ),
            ),
            Gap.w12,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'الجزء $juz',
                    style: AppFonts.ui(
                      size: 15,
                      weight: FontWeight.w800,
                      color: c.ink,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '$names${content.length > 4 ? ' …' : ''}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppFonts.ui(size: 11.5, color: c.inkFaint),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: c.inkFaint),
          ],
        ),
      ),
    );
  }
}

class _ContinueButton extends StatelessWidget {
  const _ContinueButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bookmarks = context.watch<BookmarksController>();
    final c = context.c;
    return Padding(
      padding: const EdgeInsets.only(bottom: 78),
      child: FloatingActionButton.extended(
        onPressed: onTap,
        backgroundColor: c.primary,
        foregroundColor: c.onPrimary,
        icon: const Icon(Icons.play_arrow_rounded),
        label: Text(
          'تابع ${quran.getSurahNameArabic(bookmarks.lastReadSurah!)}',
          style: AppFonts.ui(size: 13, weight: FontWeight.w700),
        ),
      ),
    );
  }
}
