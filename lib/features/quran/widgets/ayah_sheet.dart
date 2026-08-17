import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:quran/quran.dart' as quran;
import 'package:share_plus/share_plus.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/ui/islamic_patterns.dart';
import '../../../data/repositories/tafseer_repository.dart';
import '../../../state/bookmarks_controller.dart';
import '../../../state/settings_controller.dart';

/// The action sheet shown when a verse is tapped: the verse itself, its
/// tafsir, and what you can do with it.
Future<void> showAyahSheet(
  BuildContext context, {
  required int surah,
  required int verse,
  VoidCallback? onContinueHere,
}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (_) =>
        AyahSheet(surah: surah, verse: verse, onContinueHere: onContinueHere),
  );
}

class AyahSheet extends StatelessWidget {
  const AyahSheet({
    super.key,
    required this.surah,
    required this.verse,
    this.onContinueHere,
  });

  final int surah;
  final int verse;

  /// Supplied by the reader so "اقرأ من هنا" can also move the scroll
  /// position; absent when opened from search.
  final VoidCallback? onContinueHere;

  String get _text => quran.getVerse(surah, verse, verseEndSymbol: false);

  String get _reference =>
      'سورة ${quran.getSurahNameArabic(surah)} — الآية $verse';

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final settings = context.watch<SettingsController>();
    final bookmarks = context.watch<BookmarksController>();
    final isBookmarked = bookmarks.isBookmarked(surah, verse);

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.62,
      minChildSize: 0.4,
      maxChildSize: 0.92,
      builder: (context, scrollController) {
        return ListView(
          controller: scrollController,
          padding: const EdgeInsets.fromLTRB(Gap.lg, 0, Gap.lg, Gap.xl),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                RubElHizb(color: c.gold, size: 12),
                Gap.w8,
                Text(
                  _reference,
                  style: AppFonts.ui(
                    size: 14,
                    weight: FontWeight.w700,
                    color: c.inkMuted,
                  ),
                ),
                Gap.w8,
                RubElHizb(color: c.gold, size: 12),
              ],
            ),
            Gap.h16,
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(Gap.xl),
              decoration: BoxDecoration(
                color: c.primarySoft,
                borderRadius: Radii.allLg,
                border: Border.all(color: c.gold.withValues(alpha: 0.35)),
              ),
              child: Text(
                _text,
                textAlign: TextAlign.center,
                style: settings.quranFont.style(
                  size: settings.quranFontSize,
                  color: c.ink,
                  height: 2.0,
                ),
              ),
            ),
            Gap.h16,
            Row(
              children: [
                Expanded(
                  child: _SheetAction(
                    icon: isBookmarked
                        ? Icons.bookmark_rounded
                        : Icons.bookmark_add_outlined,
                    label: isBookmarked ? 'محفوظة' : 'حفظ',
                    highlighted: isBookmarked,
                    onTap: () {
                      final added = context.read<BookmarksController>().toggle(
                        surah,
                        verse,
                      );
                      HapticFeedback.lightImpact();
                      _toast(
                        context,
                        added ? 'أُضيفت إلى المحفوظات' : 'أُزيلت من المحفوظات',
                      );
                    },
                  ),
                ),
                Gap.w8,
                Expanded(
                  child: _SheetAction(
                    icon: Icons.copy_rounded,
                    label: 'نسخ',
                    onTap: () {
                      Clipboard.setData(
                        ClipboardData(text: '﴿ $_text ﴾\n$_reference'),
                      );
                      _toast(context, 'تم نسخ الآية');
                    },
                  ),
                ),
                Gap.w8,
                Expanded(
                  child: _SheetAction(
                    icon: Icons.ios_share_rounded,
                    label: 'مشاركة',
                    onTap: () {
                      SharePlus.instance.share(
                        ShareParams(text: '﴿ $_text ﴾\n$_reference'),
                      );
                    },
                  ),
                ),
                if (onContinueHere != null) ...[
                  Gap.w8,
                  Expanded(
                    child: _SheetAction(
                      icon: Icons.play_arrow_rounded,
                      label: 'أكمل هنا',
                      onTap: () {
                        context.read<BookmarksController>().setLastRead(
                          surah,
                          verse,
                        );
                        onContinueHere!();
                        Navigator.of(context).pop();
                        _toast(context, 'سنتابع من هذه الآية');
                      },
                    ),
                  ),
                ],
              ],
            ),
            Gap.h24,
            Row(
              children: [
                Icon(Icons.auto_stories_rounded, size: 18, color: c.primary),
                Gap.w8,
                Text(
                  'التفسير الميسّر',
                  style: AppFonts.ui(
                    size: 15,
                    weight: FontWeight.w800,
                    color: c.ink,
                  ),
                ),
              ],
            ),
            Gap.h12,
            FutureBuilder<String?>(
              future: TafseerRepository.instance.verse(surah, verse),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: Gap.xl),
                    child: Center(
                      child: CircularProgressIndicator(color: c.primary),
                    ),
                  );
                }
                final tafseer = snapshot.data;
                if (tafseer == null) {
                  return Text(
                    'لا يتوفر تفسير لهذه الآية.',
                    style: AppFonts.ui(size: 14, color: c.inkFaint),
                  );
                }
                return Text(
                  tafseer,
                  style: AppFonts.ui(size: 15, color: c.inkMuted, height: 1.95),
                );
              },
            ),
          ],
        );
      },
    );
  }

  static void _toast(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

class _SheetAction extends StatelessWidget {
  const _SheetAction({
    required this.icon,
    required this.label,
    required this.onTap,
    this.highlighted = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final fg = highlighted ? c.onPrimary : c.primary;
    return Material(
      color: highlighted ? c.primary : c.surfaceAlt,
      borderRadius: Radii.allMd,
      child: InkWell(
        onTap: onTap,
        borderRadius: Radii.allMd,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: Gap.md),
          child: Column(
            children: [
              Icon(icon, size: 21, color: fg),
              Gap.h4,
              Text(
                label,
                style: AppFonts.ui(
                  size: 11,
                  weight: FontWeight.w700,
                  color: fg,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
