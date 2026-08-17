import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/azkar.dart';

/// Loads and caches `assets/azkar.json`.
///
/// The old screens re-read and re-parsed the whole file on every navigation;
/// this decodes once per process and hands out immutable lists.
class AzkarRepository {
  AzkarRepository._();

  static final AzkarRepository instance = AzkarRepository._();

  Map<String, List<Dhikr>>? _cache;
  Future<Map<String, List<Dhikr>>>? _pending;

  Future<Map<String, List<Dhikr>>> _load() {
    if (_cache != null) return Future.value(_cache);
    return _pending ??= rootBundle.loadString('assets/azkar.json').then((raw) {
      final decoded = json.decode(raw) as Map<String, dynamic>;
      final result = <String, List<Dhikr>>{};
      for (final entry in decoded.entries) {
        final items = entry.value;
        if (items is! List) continue;
        result[entry.key] = List.unmodifiable(
          items
              .whereType<Map<String, dynamic>>()
              .map(Dhikr.fromMap)
              .where((d) => d.content.isNotEmpty),
        );
      }
      _cache = Map.unmodifiable(result);
      _pending = null;
      return _cache!;
    });
  }

  Future<List<Dhikr>> category(String key) async {
    final data = await _load();
    return data[key] ?? const [];
  }

  /// Total number of azkar across every category — shown on the home screen.
  Future<int> totalCount() async {
    final data = await _load();
    return data.values.fold<int>(0, (sum, list) => sum + list.length);
  }
}
