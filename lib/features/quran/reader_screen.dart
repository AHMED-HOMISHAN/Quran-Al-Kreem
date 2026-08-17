import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:quran/quran.dart' as quran;
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_typography.dart';
import '../../core/ui/islamic_patterns.dart';
import '../../data/models/surah_info.dart';
import '../../state/bookmarks_controller.dart';
import '../../state/khatmah_controller.dart';
import '../../state/settings_controller.dart';
import 'widgets/ayah_sheet.dart';
import 'widgets/reader_settings_sheet.dart';
import 'widgets/surah_plate.dart';

/// The mushaf reader.
class SurahReaderScreen extends StatefulWidget {
  const SurahReaderScreen({
    super.key,
    required this.surahNumber,
    this.initialVerse,
  });

  final int surahNumber;

  /// Verse to open at — used by "continue reading", bookmarks and search.
  final int? initialVerse;

  static Route<void> route(int surahNumber, {int? initialVerse}) {
    return MaterialPageRoute(
      builder: (_) => SurahReaderScreen(
        surahNumber: surahNumber,
        initialVerse: initialVerse,
      ),
    );
  }

  @override
  State<SurahReaderScreen> createState() => _SurahReaderScreenState();
}

class _SurahReaderScreenState extends State<SurahReaderScreen> {
  final ItemScrollController _scrollController = ItemScrollController();
  final ItemPositionsListener _positions = ItemPositionsListener.create();

  late int _surahNumber = widget.surahNumber;
  late SurahInfo _surah = SurahInfo.of(_surahNumber);

  /// The verse currently at the top of the viewport, 1-based.
  int _visibleVerse = 1;

  /// Temporary highlight for a verse we jumped to; fades out on its own so it
  /// does not get confused with a bookmark.
  int? _spotlightVerse;

  Timer? _saveDebounce;
  Timer? _spotlightTimer;

  /// List index 0 is the surah plate, so verse `n` lives at index `n`.
  int get _itemCount => _surah.verseCount + 1;

  @override
  void initState() {
    super.initState();
    _visibleVerse = widget.initialVerse ?? 1;
    if (widget.initialVerse != null) _spotlight(widget.initialVerse!);
    _positions.itemPositions.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) => _applyWakelock());
  }

  void _spotlight(int verse) {
    setState(() => _spotlightVerse = verse);
    _spotlightTimer?.cancel();
    _spotlightTimer = Timer(const Duration(seconds: 4), () {
      if (mounted) setState(() => _spotlightVerse = null);
    });
  }

  void _applyWakelock() {
    if (!mounted) return;
    WakelockPlus.toggle(
      enable: context.read<SettingsController>().keepScreenOn,
    );
  }

  void _onScroll() {
    final positions = _positions.itemPositions.value;
    if (positions.isEmpty) return;

    // The first item whose trailing edge is still below the top of the
    // viewport is the one the reader is actually looking at.
    final topmost = positions
        .where((p) => p.itemTrailingEdge > 0)
        .fold<ItemPosition?>(null, (best, p) {
          if (best == null || p.itemLeadingEdge < best.itemLeadingEdge) {
            return p;
          }
          return best;
        });
    if (topmost == null) return;

    final verse = topmost.index.clamp(1, _surah.verseCount);
    if (verse == _visibleVerse) return;
    setState(() => _visibleVerse = verse);
    _scheduleSave();
  }

  /// Reading position is written at most once a second — scrolling a long
  /// surah should not hammer shared preferences.
  void _scheduleSave() {
    _saveDebounce?.cancel();
    _saveDebounce = Timer(const Duration(seconds: 1), () {
      if (!mounted) return;
      context.read<BookmarksController>().setLastRead(
        _surahNumber,
        _visibleVerse,
      );
      context.read<KhatmahController>().recordPage(
        quran.getPageNumber(_surahNumber, _visibleVerse),
      );
    });
  }

  void _openSurah(int number, {int? verse}) {
    setState(() {
      _surahNumber = number;
      _surah = SurahInfo.of(number);
      _visibleVerse = verse ?? 1;
      _spotlightVerse = null;
    });
    _scrollController.jumpTo(index: verse ?? 0);
    if (verse != null) _spotlight(verse);
    _scheduleSave();
  }

  void _jumpToVerse(int verse) {
    _spotlight(verse);
    _scrollController.scrollTo(
      index: verse,
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOutCubic,
      alignment: 0.12,
    );
  }

  Future<void> _promptJump() async {
    final controller = TextEditingController();
    final verse = await showDialog<int>(
      context: context,
      builder: (context) {
        final c = context.c;
        return AlertDialog(
          backgroundColor: c.surface,
          shape: const RoundedRectangleBorder(borderRadius: Radii.allLg),
          title: Text(
            'الانتقال إلى آية',
            style: AppFonts.ui(size: 16, weight: FontWeight.w800, color: c.ink),
          ),
          content: TextField(
            controller: controller,
            autofocus: true,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              hintText: 'رقم الآية (١ - ${_surah.verseCount})',
              filled: true,
              fillColor: c.surfaceAlt,
              border: const OutlineInputBorder(
                borderRadius: Radii.allMd,
                borderSide: BorderSide.none,
              ),
            ),
            onSubmitted: (value) =>
                Navigator.pop(context, int.tryParse(value.trim())),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('إلغاء'),
            ),
            FilledButton(
              onPressed: () =>
                  Navigator.pop(context, int.tryParse(controller.text.trim())),
              child: const Text('انتقال'),
            ),
          ],
        );
      },
    );

    if (verse != null && verse >= 1 && verse <= _surah.verseCount) {
      _jumpToVerse(verse);
    }
  }

  @override
  void dispose() {
    _saveDebounce?.cancel();
    _spotlightTimer?.cancel();
    _positions.itemPositions.removeListener(_onScroll);
    WakelockPlus.disable();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final settings = context.watch<SettingsController>();
    final bookmarks = context.watch<BookmarksController>();

    return Scaffold(
      backgroundColor: c.background,
      body: Column(
        children: [
          _ReaderBar(
            surah: _surah,
            verse: _visibleVerse,
            onSettings: () => showReaderSettings(context),
            onJump: _promptJump,
          ),
          Expanded(
            child: ScrollablePositionedList.builder(
              itemScrollController: _scrollController,
              itemPositionsListener: _positions,
              initialScrollIndex: widget.initialVerse ?? 0,
              itemCount: _itemCount,
              padding: const EdgeInsets.only(bottom: Gap.xxl),
              itemBuilder: (context, index) {
                if (index == 0) return SurahPlate(surah: _surah);
                final verse = index;
                return _VerseTile(
                  // Stable handle for integration tests, which cannot match
                  // on vocalised Qur'anic text reliably.
                  key: ValueKey('verse-$verse'),
                  surah: _surahNumber,
                  verse: verse,
                  text: quran.getVerse(
                    _surahNumber,
                    verse,
                    verseEndSymbol: false,
                  ),
                  style: settings.quranFont.style(
                    size: settings.quranFontSize,
                    color: c.ink,
                    height: 2.15,
                  ),
                  bookmarked: bookmarks.isBookmarked(_surahNumber, verse),
                  spotlighted: verse == _spotlightVerse,
                  onTap: () => showAyahSheet(
                    context,
                    surah: _surahNumber,
                    verse: verse,
                    onContinueHere: () => _jumpToVerse(verse),
                  ),
                );
              },
            ),
          ),
          _ReaderFooter(
            surah: _surah,
            verse: _visibleVerse,
            onPrevious: _surahNumber > 1
                ? () => _openSurah(_surahNumber - 1)
                : null,
            onNext: _surahNumber < quran.totalSurahCount
                ? () => _openSurah(_surahNumber + 1)
                : null,
          ),
        ],
      ),
    );
  }
}

/// Top chrome: back, live surah/juz/page readout, reader controls.
class _ReaderBar extends StatelessWidget {
  const _ReaderBar({
    required this.surah,
    required this.verse,
    required this.onSettings,
    required this.onJump,
  });

  final SurahInfo surah;
  final int verse;
  final VoidCallback onSettings;
  final VoidCallback onJump;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return HeroSurface(
      gradient: c.heroGradient,
      patternOpacity: 0.10,
      cell: 40,
      borderRadius: const BorderRadius.vertical(bottom: Radii.lg),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(Gap.sm, Gap.sm, Gap.sm, Gap.md),
          child: Row(
            children: [
              IconButton(
                onPressed: () => Navigator.of(context).maybePop(),
                icon: const Icon(Icons.arrow_back_rounded),
                color: Colors.white,
                tooltip: 'رجوع',
              ),
              Expanded(
                child: Column(
                  children: [
                    Text(
                      surah.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppFonts.display(
                        size: 21,
                        weight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      'الجزء ${quran.getJuzNumber(surah.number, verse)} • '
                      'صفحة ${quran.getPageNumber(surah.number, verse)} • '
                      'آية $verse',
                      style: AppFonts.ui(
                        size: 11,
                        weight: FontWeight.w600,
                        color: Colors.white.withValues(alpha: 0.75),
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: onJump,
                icon: const Icon(Icons.my_location_rounded),
                color: Colors.white,
                tooltip: 'الانتقال إلى آية',
              ),
              IconButton(
                onPressed: onSettings,
                icon: const Icon(Icons.text_fields_rounded),
                color: Colors.white,
                tooltip: 'إعدادات القراءة',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Bottom chrome: progress through the surah and surah-to-surah navigation.
class _ReaderFooter extends StatelessWidget {
  const _ReaderFooter({
    required this.surah,
    required this.verse,
    required this.onPrevious,
    required this.onNext,
  });

  final SurahInfo surah;
  final int verse;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Container(
      decoration: BoxDecoration(
        color: c.surface,
        border: Border(top: BorderSide(color: c.outline)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: Gap.sm, vertical: 6),
          child: Row(
            children: [
              // Material mirrors chevrons under RTL, so `chevron_left` draws a
              // right-pointing glyph here — the one that reads as "go back".
              IconButton(
                onPressed: onPrevious,
                icon: const Icon(Icons.chevron_left_rounded),
                tooltip: 'السورة السابقة',
                color: c.primary,
              ),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: verse / surah.verseCount,
                        minHeight: 5,
                        backgroundColor: c.surfaceAlt,
                        valueColor: AlwaysStoppedAnimation(c.primary),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '$verse من ${surah.verseCount}',
                      style: AppFonts.ui(size: 11, color: c.inkFaint),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: onNext,
                icon: const Icon(Icons.chevron_right_rounded),
                tooltip: 'السورة التالية',
                color: c.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One verse: justified text closed by a gold ayah marker.
class _VerseTile extends StatelessWidget {
  const _VerseTile({
    super.key,
    required this.surah,
    required this.verse,
    required this.text,
    required this.style,
    required this.bookmarked,
    required this.spotlighted,
    required this.onTap,
  });

  final int surah;
  final int verse;
  final String text;
  final TextStyle style;
  final bool bookmarked;
  final bool spotlighted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final highlighted = spotlighted || bookmarked;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 350),
        margin: const EdgeInsets.symmetric(horizontal: Gap.md, vertical: 3),
        padding: const EdgeInsets.symmetric(
          horizontal: Gap.md,
          vertical: Gap.md,
        ),
        decoration: BoxDecoration(
          color: spotlighted
              ? c.gold.withValues(alpha: 0.16)
              : bookmarked
              ? c.primarySoft
              : Colors.transparent,
          borderRadius: Radii.allMd,
          border: Border(
            right: BorderSide(
              color: highlighted ? c.gold : Colors.transparent,
              width: 3,
            ),
          ),
        ),
        child: Text.rich(
          TextSpan(
            children: [
              TextSpan(text: text, style: style),
              const TextSpan(text: ' '),
              WidgetSpan(
                alignment: PlaceholderAlignment.middle,
                child: _AyahMarker(number: verse, bookmarked: bookmarked),
              ),
            ],
          ),
          textAlign: TextAlign.justify,
        ),
      ),
    );
  }
}

/// The verse number inside a small rub-el-hizb star.
class _AyahMarker extends StatelessWidget {
  const _AyahMarker({required this.number, required this.bookmarked});

  final int number;
  final bool bookmarked;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: RubElHizb(
        color: bookmarked ? c.gold : c.primary.withValues(alpha: 0.16),
        size: 30,
        child: Text(
          '$number',
          textAlign: TextAlign.center,
          style: AppFonts.ui(
            size: number > 99 ? 9 : 11,
            weight: FontWeight.w800,
            color: bookmarked ? Colors.white : c.primary,
          ),
        ),
      ),
    );
  }
}
