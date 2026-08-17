import 'package:flutter/material.dart';

/// Semantic colour tokens.
///
/// Exposed as a [ThemeExtension] so every widget can read one set of names
/// (`context.c.surface`, `context.c.gold`, …) and get the right value for the
/// active brightness without any global mutable state.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.primary,
    required this.primaryDeep,
    required this.primarySoft,
    required this.onPrimary,
    required this.gold,
    required this.goldSoft,
    required this.background,
    required this.surface,
    required this.surfaceAlt,
    required this.outline,
    required this.ink,
    required this.inkMuted,
    required this.inkFaint,
    required this.shadow,
    required this.heroTop,
    required this.heroBottom,
  });

  /// Brand emerald — the colour the app is recognised by.
  final Color primary;

  /// Darker emerald used for gradient ends and pressed states.
  final Color primaryDeep;

  /// Very light emerald wash for chips and selected rows.
  final Color primarySoft;

  /// Foreground colour that is legible on [primary].
  final Color onPrimary;

  /// Manuscript gold — reserved for accents, never for large fills.
  final Color gold;
  final Color goldSoft;

  /// Page background.
  final Color background;

  /// Raised card background.
  final Color surface;

  /// Recessed / secondary card background.
  final Color surfaceAlt;

  /// Hairline borders.
  final Color outline;

  /// Primary text.
  final Color ink;

  /// Secondary text.
  final Color inkMuted;

  /// Tertiary text and disabled glyphs.
  final Color inkFaint;

  final Color shadow;

  /// Endpoints of the emerald hero gradient used on headers.
  final Color heroTop;
  final Color heroBottom;

  List<Color> get heroGradient => [heroTop, heroBottom];

  static const AppColors light = AppColors(
    primary: Color(0xFF0B6E64),
    primaryDeep: Color(0xFF05423C),
    primarySoft: Color(0xFFE2F1ED),
    onPrimary: Color(0xFFFFFFFF),
    gold: Color(0xFFB88A2B),
    goldSoft: Color(0xFFF6E7C1),
    background: Color(0xFFF6F4EE),
    surface: Color(0xFFFFFFFF),
    surfaceAlt: Color(0xFFEDEAE1),
    outline: Color(0xFFE0DCD1),
    ink: Color(0xFF16211E),
    inkMuted: Color(0xFF5C6B65),
    inkFaint: Color(0xFF9AA7A1),
    shadow: Color(0x140B6E64),
    heroTop: Color(0xFF0E8374),
    heroBottom: Color(0xFF054A43),
  );

  static const AppColors dark = AppColors(
    primary: Color(0xFF2AA98F),
    primaryDeep: Color(0xFF0A342F),
    primarySoft: Color(0xFF11302B),
    onPrimary: Color(0xFF04211D),
    gold: Color(0xFFDCB55E),
    goldSoft: Color(0xFF3A2F16),
    background: Color(0xFF0A100E),
    surface: Color(0xFF141C19),
    surfaceAlt: Color(0xFF1C2622),
    outline: Color(0xFF27332E),
    ink: Color(0xFFE9F1ED),
    inkMuted: Color(0xFF9BACA5),
    inkFaint: Color(0xFF6B7C76),
    shadow: Color(0x66000000),
    heroTop: Color(0xFF10564D),
    heroBottom: Color(0xFF061F1C),
  );

  @override
  AppColors copyWith({
    Color? primary,
    Color? primaryDeep,
    Color? primarySoft,
    Color? onPrimary,
    Color? gold,
    Color? goldSoft,
    Color? background,
    Color? surface,
    Color? surfaceAlt,
    Color? outline,
    Color? ink,
    Color? inkMuted,
    Color? inkFaint,
    Color? shadow,
    Color? heroTop,
    Color? heroBottom,
  }) {
    return AppColors(
      primary: primary ?? this.primary,
      primaryDeep: primaryDeep ?? this.primaryDeep,
      primarySoft: primarySoft ?? this.primarySoft,
      onPrimary: onPrimary ?? this.onPrimary,
      gold: gold ?? this.gold,
      goldSoft: goldSoft ?? this.goldSoft,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceAlt: surfaceAlt ?? this.surfaceAlt,
      outline: outline ?? this.outline,
      ink: ink ?? this.ink,
      inkMuted: inkMuted ?? this.inkMuted,
      inkFaint: inkFaint ?? this.inkFaint,
      shadow: shadow ?? this.shadow,
      heroTop: heroTop ?? this.heroTop,
      heroBottom: heroBottom ?? this.heroBottom,
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppColors(
      primary: mix(primary, other.primary),
      primaryDeep: mix(primaryDeep, other.primaryDeep),
      primarySoft: mix(primarySoft, other.primarySoft),
      onPrimary: mix(onPrimary, other.onPrimary),
      gold: mix(gold, other.gold),
      goldSoft: mix(goldSoft, other.goldSoft),
      background: mix(background, other.background),
      surface: mix(surface, other.surface),
      surfaceAlt: mix(surfaceAlt, other.surfaceAlt),
      outline: mix(outline, other.outline),
      ink: mix(ink, other.ink),
      inkMuted: mix(inkMuted, other.inkMuted),
      inkFaint: mix(inkFaint, other.inkFaint),
      shadow: mix(shadow, other.shadow),
      heroTop: mix(heroTop, other.heroTop),
      heroBottom: mix(heroBottom, other.heroBottom),
    );
  }
}

extension AppColorsContext on BuildContext {
  /// Shorthand for the active [AppColors] token set.
  AppColors get c => Theme.of(this).extension<AppColors>()!;

  bool get isDark => Theme.of(this).brightness == Brightness.dark;
}
