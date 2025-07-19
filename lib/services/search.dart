// ignore_for_file: no_leading_underscores_for_local_identifiers, use_full_hex_values_for_flutter_colors

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:islamic/constant.dart';
import 'package:islamic/models/tafseer.dart';
import 'package:islamic/screens/reading_page.dart';
import 'package:islamic/services/tafseer.dart';
import 'package:quran/quran.dart' as quran;

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _SearchPageState createState() => _SearchPageState();
}

List surahList = [];
List<int> numbersurah = [];
List<int> numberverse = [];
int totalNumber = 0;

class _SearchPageState extends State<SearchPage> {
  final TextEditingController _controller = TextEditingController();
  @override
  initState() {
    setState(() {
      surahList = [];
      numbersurah = [];
      numberverse = [];
      totalNumber = 0;
    });
    readTafeseerFromJson();
    super.initState();
  }

  void readTafeseerFromJson() async {
    final String response = await rootBundle.loadString('assets/tafseer.json');
    final data = await json.decode(response);

    for (var item in data["surahs"]) {
      Tafeseer.TafseerList.add(Tafseer.fromMap(item));
    }

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: colorWMode,
      appBar: AppBar(
          backgroundColor: kPrimaryColor,
          automaticallyImplyLeading: false,
          actions: [
            IconButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                icon: const Icon(
                  Icons.close,
                  color: Colors.white,
                ))
          ],
          title: const Text('بحث', style: TextStyle(color: Colors.white))),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(4.0),
            child: Row(
              children: [
                const Spacer(),
                const Padding(
                  padding: EdgeInsets.all(8.0),
                  child: Center(
                      child: Icon(
                    Icons.search_rounded,
                    color: kPrimaryColor,
                  )),
                ),
                SizedBox(
                  width: 280,
                  child: TextField(
                    onSubmitted: (_controller) {
                      searching(_controller.toString());
                      setState(() {});
                    },
                    style: GoogleFonts.amiri(
                      fontSize: 16,
                    ),
                    controller: _controller,
                    textInputAction: TextInputAction.search,
                    decoration: const InputDecoration(
                      enabledBorder: UnderlineInputBorder(
                        borderSide: BorderSide(color: Colors.transparent),
                      ),
                      hintText: 'بحث',
                      hintStyle: TextStyle(color: kPrimaryColor),
                      focusedBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: Colors.transparent),
                      ),
                    ),
                  ),
                ),
                const Spacer(),
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    color: const Color(0xfffbde1e5),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Center(
                        child: Text(
                      totalNumber.toString(),
                      style: const TextStyle(color: kPrimaryColor),
                    )),
                  ),
                ),
                const SizedBox(
                  width: 5,
                ),
              ],
            ),
          ),
          Container(
            height: 70,
            color: const Color.fromARGB(255, 82, 132, 137),
            child: ListTile(
              title: Text(
                'ملاحظه هامه :',
                style: GoogleFonts.amiri(
                  fontSize: 17,
                  color: Colors.amberAccent,
                ),
              ),
              subtitle: Text(
                'عند البحث يجب مراعاة التشكيل .',
                style: GoogleFonts.amiri(
                  fontSize: 17,
                  color: Colors.amberAccent,
                ),
              ),
            ),
          ),
          Expanded(
            child: surahList.isEmpty
                ? const Center(
                    child: Icon(
                      Icons.search_off,
                      size: 60,
                      color: kPrimaryColor,
                    ),
                  )
                : ListView.separated(
                    itemCount: surahList.length,
                    shrinkWrap: true,
                    itemBuilder: (context, index) {
                      return Padding(
                        padding: const EdgeInsets.fromLTRB(5, 2, 5, 2),
                        child: GestureDetector(
                          onTap: () async {
                            setState(() {});
                            await Tafeseer.showModalSheet(
                                context: context,
                                surhaName: quran
                                    .getSurahNameArabic(numbersurah[index]),
                                surha: quran.getVerse(
                                    numbersurah[index], numberverse[index],
                                    verseEndSymbol: false),
                                surhaNumber: numbersurah[index],
                                surhaPosition: JumpToAyah.position,
                                ayahaNumber: numberverse[index],
                                saving: false);

                            setState(() {});
                          },
                          child: Container(
                            decoration: BoxDecoration(
                                color: kPrimaryColor,
                                borderRadius: BorderRadius.circular(5)),
                            child: ListTile(
                              title: Text(
                                quran.getVerse(
                                    numbersurah[index], numberverse[index],
                                    verseEndSymbol: true),
                                style: GoogleFonts.amiri(
                                  color: Colors.white,
                                  fontSize: 18,
                                ),
                              ),
                              subtitle: Text(
                                'سورة ${quran.getSurahNameArabic(numbersurah[index])}',
                                style: GoogleFonts.amiri(
                                  color: Colors.amberAccent,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                    separatorBuilder: (BuildContext context, int index) {
                      return const Divider(
                        color: Colors.white,
                        height: 5,
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

void searching(String input) {
  var word = quran.searchWords([input, input, input]);

  word.forEach((key, value) {
    if (key == 'occurences') {
      totalNumber = value;
    }
    if (key == 'result') {
      surahList = value;
    }
  });
  for (var i in surahList) {
    numbersurah.add(i['surah']);
    numberverse.add(i['verse']);
  }
}
