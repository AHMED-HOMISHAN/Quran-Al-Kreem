import 'package:flutter/material.dart';

/// One dhikr / du'a entry from `assets/azkar.json`.
class Dhikr {
  const Dhikr({
    required this.content,
    required this.repeat,
    required this.description,
    required this.reference,
  });

  factory Dhikr.fromMap(Map<String, dynamic> map) {
    return Dhikr(
      content: (map['content'] ?? '').toString().trim(),
      repeat: int.tryParse((map['count'] ?? '1').toString().trim()) ?? 1,
      description: (map['description'] ?? '').toString().trim(),
      reference: (map['reference'] ?? '').toString().trim(),
    );
  }

  final String content;

  /// How many times the dhikr is repeated. Drives the tap counter.
  final int repeat;
  final String description;
  final String reference;
}

/// A named group of azkar, backed by one key in `assets/azkar.json`.
class AzkarCategory {
  const AzkarCategory({
    required this.key,
    required this.title,
    required this.icon,
    required this.subtitle,
    required this.family,
  });

  final String key;
  final String title;
  final String subtitle;
  final IconData icon;
  final AzkarFamily family;

  static const List<AzkarCategory> all = [
    AzkarCategory(
      key: 'chapters',
      title: 'أذكار الصباح',
      subtitle: 'حصن يومك من الفجر',
      icon: Icons.wb_twilight_rounded,
      family: AzkarFamily.athkar,
    ),
    AzkarCategory(
      key: 'chapters1',
      title: 'أذكار المساء',
      subtitle: 'ما يقال بعد العصر',
      icon: Icons.nights_stay_rounded,
      family: AzkarFamily.athkar,
    ),
    AzkarCategory(
      key: 'chapters3',
      title: 'أذكار الاستيقاظ',
      subtitle: 'أول ما تفتح عينيك',
      icon: Icons.alarm_rounded,
      family: AzkarFamily.athkar,
    ),
    AzkarCategory(
      key: 'chapters4',
      title: 'أذكار النوم',
      subtitle: 'تنام على ذكر الله',
      icon: Icons.bedtime_rounded,
      family: AzkarFamily.athkar,
    ),
    AzkarCategory(
      key: 'chapters6',
      title: 'أذكار بعد الصلاة',
      subtitle: 'أدبار الصلوات المكتوبة',
      icon: Icons.mosque_rounded,
      family: AzkarFamily.athkar,
    ),
    AzkarCategory(
      key: 'chapters5',
      title: 'تسابيح',
      subtitle: 'الباقيات الصالحات',
      icon: Icons.auto_awesome_rounded,
      family: AzkarFamily.athkar,
    ),
    AzkarCategory(
      key: 'chapters7',
      title: 'أدعية قرآنية',
      subtitle: 'دعاء من كتاب الله',
      icon: Icons.menu_book_rounded,
      family: AzkarFamily.dua,
    ),
    AzkarCategory(
      key: 'chapters8',
      title: 'أدعية الأنبياء',
      subtitle: 'دعوات المرسلين',
      icon: Icons.star_rounded,
      family: AzkarFamily.dua,
    ),
  ];

  static List<AzkarCategory> of(AzkarFamily family) =>
      all.where((c) => c.family == family).toList(growable: false);
}

enum AzkarFamily { athkar, dua }
