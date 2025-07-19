// ignore_for_file: unused_import

import 'dart:convert';

class Tafseer {
  String surah;
  List ayahs;

  Tafseer({
    required this.surah,
    required this.ayahs,
    // required this.numberInSurah,
    // required this.text,
  });
  factory Tafseer.fromMap(Map<String, dynamic> json) => Tafseer(
        surah: json["surah"],
        ayahs: json["ayahs"],
      );
}
