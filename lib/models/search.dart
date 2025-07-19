// ignore_for_file: unused_import

import 'dart:convert';

class Search {
  String occurences;
  List result;

  Search({
    required this.occurences,
    required this.result,
    // required this.numberInSurah,
    // required this.text,
  });
  factory Search.fromMap(Map<String, dynamic> json) => Search(
        occurences: json["occurences"],
        result: json["result"],
      );
}
