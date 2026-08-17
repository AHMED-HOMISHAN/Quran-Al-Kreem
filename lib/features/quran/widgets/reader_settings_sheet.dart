import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_typography.dart';
import '../../../state/settings_controller.dart';

/// Typography and comfort controls for the reader.
Future<void> showReaderSettings(BuildContext context) {
  return showModalBottomSheet(
    context: context,
    builder: (_) => const ReaderSettingsSheet(),
  );
}

class ReaderSettingsSheet extends StatelessWidget {
  const ReaderSettingsSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final settings = context.watch<SettingsController>();

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(Gap.lg, 0, Gap.lg, Gap.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'إعدادات القراءة',
              textAlign: TextAlign.center,
              style: AppFonts.ui(
                size: 16,
                weight: FontWeight.w800,
                color: c.ink,
              ),
            ),
            Gap.h24,
            _Label(
              'حجم الخط',
              trailing: settings.quranFontSize.round().toString(),
            ),
            Row(
              children: [
                Icon(Icons.text_decrease_rounded, color: c.inkFaint, size: 20),
                Expanded(
                  child: Slider(
                    value: settings.quranFontSize,
                    min: SettingsController.minFontSize,
                    max: SettingsController.maxFontSize,
                    divisions:
                        (SettingsController.maxFontSize -
                                SettingsController.minFontSize)
                            .round(),
                    onChanged: context
                        .read<SettingsController>()
                        .setQuranFontSize,
                  ),
                ),
                Icon(Icons.text_increase_rounded, color: c.inkFaint, size: 24),
              ],
            ),
            Gap.h8,
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(Gap.lg),
              decoration: BoxDecoration(
                color: c.surfaceAlt,
                borderRadius: Radii.allMd,
              ),
              child: Text(
                'إِنَّ مَعَ الْعُسْرِ يُسْرًا',
                textAlign: TextAlign.center,
                style: settings.quranFont.style(
                  size: settings.quranFontSize,
                  color: c.ink,
                  height: 1.9,
                ),
              ),
            ),
            Gap.h24,
            const _Label('نوع الخط'),
            _Segmented<QuranFont>(
              values: QuranFont.values,
              selected: settings.quranFont,
              labelOf: (font) => font.label,
              onSelect: context.read<SettingsController>().setQuranFont,
            ),
            Gap.h24,
            const _Label('المظهر'),
            _Segmented<ThemeMode>(
              values: const [ThemeMode.light, ThemeMode.dark, ThemeMode.system],
              selected: settings.themeMode,
              labelOf: (mode) => switch (mode) {
                ThemeMode.light => 'فاتح',
                ThemeMode.dark => 'داكن',
                ThemeMode.system => 'النظام',
              },
              onSelect: context.read<SettingsController>().setThemeMode,
            ),
            Gap.h16,
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              value: settings.keepScreenOn,
              onChanged: context.read<SettingsController>().setKeepScreenOn,
              title: Text(
                'إبقاء الشاشة مضاءة',
                style: AppFonts.ui(
                  size: 15,
                  weight: FontWeight.w600,
                  color: c.ink,
                ),
              ),
              subtitle: Text(
                'لا تنطفئ الشاشة أثناء القراءة',
                style: AppFonts.ui(size: 12, color: c.inkFaint),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text, {this.trailing});

  final String text;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Padding(
      padding: const EdgeInsets.only(bottom: Gap.sm),
      child: Row(
        children: [
          Text(
            text,
            style: AppFonts.ui(
              size: 13,
              weight: FontWeight.w700,
              color: c.inkMuted,
            ),
          ),
          const Spacer(),
          if (trailing != null)
            Text(
              trailing!,
              style: AppFonts.ui(
                size: 13,
                weight: FontWeight.w700,
                color: c.primary,
              ),
            ),
        ],
      ),
    );
  }
}

/// Rounded segmented control used throughout settings.
class _Segmented<T> extends StatelessWidget {
  const _Segmented({
    required this.values,
    required this.selected,
    required this.labelOf,
    required this.onSelect,
  });

  final List<T> values;
  final T selected;
  final String Function(T) labelOf;
  final ValueChanged<T> onSelect;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: c.surfaceAlt,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        children: [
          for (final value in values)
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onSelect(value),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: value == selected ? c.primary : Colors.transparent,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    labelOf(value),
                    textAlign: TextAlign.center,
                    style: AppFonts.ui(
                      size: 13,
                      weight: FontWeight.w700,
                      color: value == selected ? c.onPrimary : c.inkMuted,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
