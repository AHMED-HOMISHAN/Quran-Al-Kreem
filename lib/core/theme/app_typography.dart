import 'package:flutter/material.dart';

/// The three type voices of the app.
///
/// * [ui] — Tajawal, for everything chrome-like: labels, buttons, numbers.
/// * [display] — Amiri, for Arabic headings and surah names.
/// * [mushaf] — KFGQPC Uthman Taha Naskh, for Qur'anic text only.
///
/// All three are bundled with the app rather than fetched from Google Fonts at
/// runtime, so the app needs no network access and never renders a frame in a
/// fallback face.
abstract final class AppFonts {
  static const String mushafFamily = 'UthmanTaha';
  static const String uiFamily = 'Tajawal';
  static const String displayFamily = 'Amiri';

  static TextStyle ui({
    double? size,
    FontWeight? weight,
    Color? color,
    double? height,
    double? letterSpacing,
  }) {
    return TextStyle(
      fontFamily: uiFamily,
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  static TextStyle display({
    double? size,
    FontWeight? weight,
    Color? color,
    double? height,
  }) {
    return TextStyle(
      fontFamily: displayFamily,
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
    );
  }

  static TextStyle mushaf({double? size, Color? color, double? height}) {
    return TextStyle(
      fontFamily: mushafFamily,
      fontSize: size,
      color: color,
      height: height,
    );
  }
}

/// The font the reader renders Qur'anic text in. Persisted in settings.
enum QuranFont {
  uthmani('عثماني', AppFonts.mushafFamily),
  amiri('أميري', AppFonts.displayFamily);

  const QuranFont(this.label, this._family);

  final String label;
  final String _family;

  TextStyle style({
    required double size,
    required Color color,
    double? height,
  }) {
    return TextStyle(
      fontFamily: _family,
      fontSize: size,
      color: color,
      height: height,
    );
  }
}
