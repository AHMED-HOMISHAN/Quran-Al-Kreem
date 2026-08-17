import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_typography.dart';
import '../../core/ui/app_card.dart';
import '../../core/ui/islamic_patterns.dart';
import '../../core/ui/layout.dart';
import '../../data/repositories/quran_search_repository.dart';
import '../quran/reader_screen.dart';
import '../quran/widgets/ayah_sheet.dart';

/// Full-text search across the mushaf, without needing the harakat.
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  static const List<String> _suggestions = [
    'الرحمن',
    'الصبر',
    'التقوى',
    'الجنة',
    'الوالدين',
    'الرزق',
    'التوبة',
    'الصلاة',
  ];

  final TextEditingController _query = TextEditingController();
  Timer? _debounce;

  List<SearchHit> _hits = const [];
  bool _searching = false;
  bool _hasSearched = false;

  @override
  void initState() {
    super.initState();
    QuranSearchRepository.instance.warmUp();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _query.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    _debounce?.cancel();
    if (value.trim().isEmpty) {
      setState(() {
        _hits = const [];
        _hasSearched = false;
        _searching = false;
      });
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 350), () => _run(value));
  }

  Future<void> _run(String value) async {
    setState(() => _searching = true);
    final hits = await QuranSearchRepository.instance.search(value);
    if (!mounted) return;
    setState(() {
      _hits = hits;
      _searching = false;
      _hasSearched = true;
    });
  }

  void _useSuggestion(String term) {
    _query.text = term;
    _run(term);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Scaffold(
      backgroundColor: c.background,
      body: Column(
        children: [
          _SearchHeader(
            controller: _query,
            onChanged: _onChanged,
            resultCount: _hasSearched ? _hits.length : null,
          ),
          Expanded(child: _body(context)),
        ],
      ),
    );
  }

  Widget _body(BuildContext context) {
    final c = context.c;

    if (_searching) {
      return Center(child: CircularProgressIndicator(color: c.primary));
    }

    if (!_hasSearched) {
      return SingleChildScrollView(
        padding: const EdgeInsets.all(Gap.xl),
        child: Column(
          children: [
            Gap.h24,
            RubElHizb(color: c.primarySoft, size: 96),
            Gap.h24,
            Text(
              'ابحث في كتاب الله',
              style: AppFonts.ui(
                size: 18,
                weight: FontWeight.w800,
                color: c.ink,
              ),
            ),
            Gap.h8,
            Text(
              'اكتب الكلمة كما تنطقها — لا حاجة للتشكيل.',
              textAlign: TextAlign.center,
              style: AppFonts.ui(size: 14, color: c.inkMuted, height: 1.7),
            ),
            Gap.h32,
            Wrap(
              spacing: Gap.sm,
              runSpacing: Gap.sm,
              alignment: WrapAlignment.center,
              children: [
                for (final term in _suggestions)
                  Pressable(
                    onTap: () => _useSuggestion(term),
                    child: Pill(
                      label: term,
                      icon: Icons.search_rounded,
                      color: c.primary,
                      background: c.primarySoft,
                    ),
                  ),
              ],
            ),
          ],
        ),
      );
    }

    if (_hits.isEmpty) {
      return const EmptyState(
        icon: Icons.search_off_rounded,
        title: 'لا توجد نتائج',
        message: 'جرّب كلمة أخرى أو جزءًا من الكلمة.',
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(Gap.lg),
      itemCount: _hits.length,
      separatorBuilder: (_, __) => Gap.h8,
      itemBuilder: (context, index) => _HitCard(
        hit: _hits[index],
        onTap: () => showAyahSheet(
          context,
          surah: _hits[index].surah,
          verse: _hits[index].verse,
        ),
        onOpen: () => Navigator.of(context).push(
          SurahReaderScreen.route(
            _hits[index].surah,
            initialVerse: _hits[index].verse,
          ),
        ),
      ),
    );
  }
}

class _SearchHeader extends StatelessWidget {
  const _SearchHeader({
    required this.controller,
    required this.onChanged,
    required this.resultCount,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final int? resultCount;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return HeroSurface(
      gradient: c.heroGradient,
      borderRadius: const BorderRadius.vertical(bottom: Radii.xl),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(Gap.sm, Gap.sm, Gap.lg, Gap.lg),
          child: Row(
            children: [
              IconButton(
                onPressed: () => Navigator.of(context).maybePop(),
                icon: const Icon(Icons.arrow_back_rounded),
                color: Colors.white,
              ),
              Expanded(
                child: TextField(
                  controller: controller,
                  onChanged: onChanged,
                  autofocus: true,
                  textInputAction: TextInputAction.search,
                  style: AppFonts.ui(size: 16, color: Colors.white),
                  cursorColor: c.gold,
                  decoration: InputDecoration(
                    hintText: 'ابحث في الآيات…',
                    hintStyle: AppFonts.ui(
                      size: 15,
                      color: Colors.white.withValues(alpha: 0.6),
                    ),
                    border: InputBorder.none,
                  ),
                ),
              ),
              if (resultCount != null)
                Pill(
                  label: '$resultCount',
                  color: c.heroBottom,
                  background: c.gold,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HitCard extends StatelessWidget {
  const _HitCard({
    required this.hit,
    required this.onTap,
    required this.onOpen,
  });

  final SearchHit hit;
  final VoidCallback onTap;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final base = AppFonts.display(size: 19, color: c.ink, height: 2.0);

    return Pressable(
      onTap: onTap,
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: hit.text.substring(0, hit.matchStart)),
                  TextSpan(
                    text: hit.text.substring(hit.matchStart, hit.matchEnd),
                    style: base.copyWith(
                      color: c.primary,
                      fontWeight: FontWeight.w700,
                      backgroundColor: c.gold.withValues(alpha: 0.22),
                    ),
                  ),
                  TextSpan(text: hit.text.substring(hit.matchEnd)),
                ],
                style: base,
              ),
              textAlign: TextAlign.justify,
            ),
            Gap.h12,
            Row(
              children: [
                Pill(
                  label: 'سورة ${hit.surahName} • ${hit.verse}',
                  color: c.primary,
                  background: c.primarySoft,
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: onOpen,
                  icon: const Icon(Icons.menu_book_rounded, size: 17),
                  label: const Text('فتح في المصحف'),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
