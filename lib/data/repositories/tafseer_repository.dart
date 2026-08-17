import 'dart:convert';

import 'package:flutter/services.dart';

/// Muyassar tafsir, keyed by surah then verse.
///
/// Previously the JSON was re-parsed on every screen and the text was pulled
/// out by `toString().substring(25, …)` on the raw map — this reads the
/// `text` field properly and caches the decoded result.
class TafseerRepository {
  TafseerRepository._();

  static final TafseerRepository instance = TafseerRepository._();

  /// surah number -> list of verse texts, index 0 == verse 1.
  Map<int, List<String>>? _cache;
  Future<Map<int, List<String>>>? _pending;

  Future<Map<int, List<String>>> _load() {
    if (_cache != null) return Future.value(_cache);
    return _pending ??= rootBundle.loadString('assets/tafseer.json').then((
      raw,
    ) {
      final decoded = json.decode(raw) as Map<String, dynamic>;
      final surahs = decoded['surahs'] as List? ?? const [];
      final result = <int, List<String>>{};
      for (final surah in surahs.whereType<Map<String, dynamic>>()) {
        final number = int.tryParse('${surah['surah']}');
        if (number == null) continue;
        final ayahs = surah['ayahs'] as List? ?? const [];
        result[number] = List.unmodifiable(
          ayahs.map((a) {
            if (a is Map) return (a['text'] ?? '').toString();
            return a.toString();
          }),
        );
      }
      _cache = Map.unmodifiable(result);
      _pending = null;
      return _cache!;
    });
  }

  /// Tafsir for one verse, or `null` when it is not in the asset.
  Future<String?> verse(int surah, int verse) async {
    final data = await _load();
    final ayahs = data[surah];
    if (ayahs == null || verse < 1 || verse > ayahs.length) return null;
    final text = ayahs[verse - 1].trim();
    return text.isEmpty ? null : text;
  }

  /// Warms the cache in the background so the first ayah tap is instant.
  void warmUp() => _load();
}
