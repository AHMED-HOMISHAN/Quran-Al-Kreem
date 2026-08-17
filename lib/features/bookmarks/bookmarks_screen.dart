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
import '../../state/bookmarks_controller.dart';
import '../quran/reader_screen.dart';
import '../quran/widgets/ayah_sheet.dart';

/// Every verse the user has saved.
class BookmarksScreen extends StatelessWidget {
  const BookmarksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final controller = context.watch<BookmarksController>();
    final bookmarks = controller.bookmarks;

    return Scaffold(
      backgroundColor: c.background,
      body: Column(
        children: [
          _Header(
            count: bookmarks.length,
            onClear: bookmarks.isEmpty ? null : () => _confirmClear(context),
          ),
          Expanded(
            child: bookmarks.isEmpty
                ? const EmptyState(
                    icon: Icons.bookmark_border_rounded,
                    title: 'لا توجد آيات محفوظة',
                    message:
                        'اضغط على أي آية أثناء القراءة ثم اختر «حفظ» '
                        'لتجدها هنا.',
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(Gap.lg),
                    itemCount: bookmarks.length,
                    separatorBuilder: (_, __) => Gap.h8,
                    itemBuilder: (context, index) {
                      final bookmark = bookmarks[index];
                      return Dismissible(
                        key: ValueKey('${bookmark.surah}:${bookmark.verse}'),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          alignment: AlignmentDirectional.centerEnd,
                          padding: const EdgeInsets.symmetric(
                            horizontal: Gap.xl,
                          ),
                          decoration: BoxDecoration(
                            color: c.gold.withValues(alpha: 0.18),
                            borderRadius: Radii.allLg,
                          ),
                          child: Icon(
                            Icons.delete_outline_rounded,
                            color: c.gold,
                          ),
                        ),
                        onDismissed: (_) => context
                            .read<BookmarksController>()
                            .remove(bookmark),
                        child: _BookmarkCard(bookmark: bookmark),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  static Future<void> _confirmClear(BuildContext context) async {
    final controller = context.read<BookmarksController>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: context.c.surface,
        shape: const RoundedRectangleBorder(borderRadius: Radii.allLg),
        title: const Text('حذف كل المحفوظات؟'),
        content: const Text('لا يمكن التراجع عن هذا الإجراء.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('تراجع'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
    if (confirmed ?? false) controller.clearAll();
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.count, required this.onClear});

  final int count;
  final VoidCallback? onClear;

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
          child: Row(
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
                      'الآيات المحفوظة',
                      style: AppFonts.ui(
                        size: 17,
                        weight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      '$count آية',
                      style: AppFonts.ui(
                        size: 12,
                        color: Colors.white.withValues(alpha: 0.72),
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: onClear,
                icon: const Icon(Icons.delete_sweep_outlined),
                color: onClear == null
                    ? Colors.white.withValues(alpha: 0.35)
                    : Colors.white,
                tooltip: 'حذف الكل',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BookmarkCard extends StatelessWidget {
  const _BookmarkCard({required this.bookmark});

  final Bookmark bookmark;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final text = quran.getVerse(
      bookmark.surah,
      bookmark.verse,
      verseEndSymbol: false,
    );

    return Pressable(
      onTap: () =>
          showAyahSheet(context, surah: bookmark.surah, verse: bookmark.verse),
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              text,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.justify,
              style: AppFonts.display(size: 19, color: c.ink, height: 2.0),
            ),
            Gap.h12,
            Row(
              children: [
                Pill(
                  label: bookmark.reference,
                  color: c.primary,
                  background: c.primarySoft,
                ),
                const Spacer(),
                Text(
                  Ar.shortDate(bookmark.savedAt),
                  style: AppFonts.ui(size: 10.5, color: c.inkFaint),
                ),
                Gap.w8,
                IconButton(
                  visualDensity: VisualDensity.compact,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  onPressed: () => Navigator.of(context).push(
                    SurahReaderScreen.route(
                      bookmark.surah,
                      initialVerse: bookmark.verse,
                    ),
                  ),
                  icon: Icon(
                    Icons.menu_book_rounded,
                    size: 19,
                    color: c.primary,
                  ),
                  tooltip: 'فتح في المصحف',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
