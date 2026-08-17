import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/ui/islamic_patterns.dart';
import '../../../data/models/surah_info.dart';

/// The illuminated plate that opens every surah — an arched frame carrying the
/// surah name, its particulars, and the basmala.
class SurahPlate extends StatelessWidget {
  const SurahPlate({super.key, required this.surah});

  final SurahInfo surah;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Padding(
      padding: const EdgeInsets.fromLTRB(Gap.lg, Gap.lg, Gap.lg, Gap.xl),
      child: Column(
        children: [
          ClipPath(
            clipper: ShapeBorderClipper(shape: const MihrabBorder()),
            child: HeroSurface(
              gradient: c.heroGradient,
              patternOpacity: 0.14,
              cell: 44,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(Gap.lg, 40, Gap.lg, Gap.xl),
                child: Column(
                  children: [
                    Text(
                      'سورة ${surah.name}',
                      textAlign: TextAlign.center,
                      style: AppFonts.display(
                        size: 34,
                        weight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    Gap.h12,
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: Gap.xxl),
                      child: ArabesqueDivider(
                        color: c.gold.withValues(alpha: 0.8),
                      ),
                    ),
                    Gap.h12,
                    Text(
                      '${surah.revelationLabel} • ${surah.verseCount} آية • '
                      'الجزء ${surah.juz}',
                      style: AppFonts.ui(
                        size: 13,
                        weight: FontWeight.w600,
                        color: Colors.white.withValues(alpha: 0.85),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (surah.showsBasmala) ...[
            Gap.h24,
            SvgPicture.asset(
              'assets/svgs/bismillah.svg',
              height: 40,
              colorFilter: ColorFilter.mode(c.ink, BlendMode.srcIn),
            ),
          ],
        ],
      ),
    );
  }
}
