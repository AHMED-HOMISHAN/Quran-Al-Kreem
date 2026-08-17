import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_typography.dart';
import '../../core/ui/app_card.dart';
import '../../core/ui/islamic_patterns.dart';
import '../../core/ui/layout.dart';
import '../../core/utils/arabic.dart';
import '../../data/static/cities.dart';
import '../../state/settings_controller.dart';

/// Choose the city prayer times are calculated for.
///
/// A list rather than GPS: the app needs no location permission, and the
/// coordinates of a city are more than precise enough for prayer times.
class CityPickerScreen extends StatefulWidget {
  const CityPickerScreen({super.key});

  @override
  State<CityPickerScreen> createState() => _CityPickerScreenState();
}

class _CityPickerScreenState extends State<CityPickerScreen> {
  final TextEditingController _query = TextEditingController();

  List<City> get _results {
    final term = Ar.normalize(_query.text);
    if (term.isEmpty) return City.all;
    return City.all
        .where(
          (city) =>
              Ar.normalize(city.name).contains(term) ||
              Ar.normalize(city.country).contains(term),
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
    final settings = context.watch<SettingsController>();
    final results = _results;

    return Scaffold(
      backgroundColor: c.background,
      body: Column(
        children: [
          HeroSurface(
            gradient: c.heroGradient,
            borderRadius: const BorderRadius.vertical(bottom: Radii.xl),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  Gap.sm,
                  Gap.sm,
                  Gap.lg,
                  Gap.lg,
                ),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.of(context).maybePop(),
                      icon: const Icon(Icons.arrow_back_rounded),
                      color: Colors.white,
                    ),
                    Expanded(
                      child: TextField(
                        controller: _query,
                        onChanged: (_) => setState(() {}),
                        style: AppFonts.ui(size: 16, color: Colors.white),
                        cursorColor: c.gold,
                        decoration: InputDecoration(
                          hintText: 'ابحث عن مدينتك…',
                          hintStyle: AppFonts.ui(
                            size: 15,
                            color: Colors.white.withValues(alpha: 0.6),
                          ),
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: results.isEmpty
                ? const EmptyState(
                    icon: Icons.location_off_rounded,
                    title: 'لم نجد هذه المدينة',
                    message: 'اختر أقرب مدينة إليك — الفرق في المواقيت دقائق.',
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(Gap.lg),
                    itemCount: results.length,
                    separatorBuilder: (_, __) => Gap.h8,
                    itemBuilder: (context, index) {
                      final city = results[index];
                      final selected = city.id == settings.city.id;
                      return Pressable(
                        onTap: () {
                          context.read<SettingsController>().setCity(city);
                          Navigator.of(context).maybePop();
                        },
                        child: AppCard(
                          padding: const EdgeInsets.symmetric(
                            horizontal: Gap.lg,
                            vertical: Gap.md,
                          ),
                          color: selected ? c.primarySoft : null,
                          border: Border.all(
                            color: selected ? c.primary : c.outline,
                          ),
                          child: Row(
                            children: [
                              Icon(
                                selected
                                    ? Icons.check_circle_rounded
                                    : Icons.place_outlined,
                                color: selected ? c.primary : c.inkFaint,
                                size: 21,
                              ),
                              Gap.w12,
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      city.name,
                                      style: AppFonts.ui(
                                        size: 15,
                                        weight: FontWeight.w700,
                                        color: c.ink,
                                      ),
                                    ),
                                    Text(
                                      city.country,
                                      style: AppFonts.ui(
                                        size: 11.5,
                                        color: c.inkFaint,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
