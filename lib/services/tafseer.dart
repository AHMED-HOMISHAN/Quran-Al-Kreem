// ignore_for_file: use_build_context_synchronously, non_constant_identifier_names, use_full_hex_values_for_flutter_colors

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:islamic/constant.dart';
import 'package:islamic/models/tafseer.dart';
import 'package:islamic/screens/home.dart';
import 'package:islamic/screens/reading_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Tafeseer {
  static List<Tafseer> TafseerList = [];
  static Future<void> showModalSheet({
    required BuildContext context,
    required String surhaName,
    required String surha,
    required int surhaNumber,
    required double surhaPosition,
    required int ayahaNumber,
    required bool saving,
  }) async {
    await showModalBottomSheet(
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(20),
          ),
        ),
        backgroundColor: const Color.fromARGB(226, 7, 75, 82),
        context: context,
        builder: (context) {
          return StatefulBuilder(
            builder: (context, setState) => Padding(
              padding: const EdgeInsets.all(18.0),
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    Row(
                      children: [
                        IconButton(
                            onPressed: () {
                              Clipboard.setData(ClipboardData(text: surha));
                              Fluttertoast.showToast(
                                  msg: "تم نسخ الاية",
                                  backgroundColor: const Color(0xfffbde1e5),
                                  textColor: kPrimaryColor,
                                  fontSize: 16.0);
                            },
                            icon: const Icon(
                              Icons.copy_rounded,
                              color: Colors.white,
                              size: 30,
                            )),
                        Expanded(
                            child: Center(
                                child: Text(
                          surhaName,
                          style: TextStyle(
                            fontSize: 20,
                            // fontFamily: 'UthmanTaha',
                            color: Colors.white,
                          ),
                        ))),
                        saving
                            ? IconButton(
                                onPressed: () async {
                                  try {
                                    SharedPreferences prefs =
                                        await SharedPreferences.getInstance();

                                    await prefs.setInt('i', ayahaNumber);
                                    await prefs.setInt('index', surhaNumber);
                                    await prefs.setDouble(
                                        'currposition', surhaPosition);
                                    setState(() {
                                      prefs.setString('Ksurah', surhaName);
                                      Ksurah = (prefs.getString('Ksurah') ??
                                          surhaName);
                                      temp = (prefs.getInt('i') ?? ayahaNumber);
                                      tempindex = (prefs.getInt('index') ??
                                          surhaNumber);
                                    });
                                  } on Exception {
                                    ////
                                  }
                                  Fluttertoast.showToast(
                                      msg: "تم حفظ الاية ",
                                      backgroundColor: const Color(0xfffbde1e5),
                                      textColor: kPrimaryColor,
                                      fontSize: 16.0);
                                },
                                icon: Icon(
                                  Icons.bookmark_add_rounded,
                                  color: temp == ayahaNumber &&
                                          tempindex == surhaNumber
                                      ? Colors.amberAccent
                                      : Colors.white,
                                  size: 30,
                                ))
                            : const SizedBox(),
                      ],
                    ),
                    const Divider(height: 30, color: Colors.white),
                    Row(
                      children: [
                        Expanded(
                            child: Center(
                          child: Text(
                            surha,
                            style: GoogleFonts.amiri(
                              fontSize: 18,
                              color: Colors.amberAccent,
                            ),
                          ),
                        ))
                      ],
                    ),
                    const Divider(height: 30, color: Colors.white),
                    Row(
                      children: [
                        Expanded(
                            child: Center(
                          child: Text(
                            TafseerList[surhaNumber - 1]
                                .ayahs[ayahaNumber - 1]
                                .toString()
                                .substring(
                                    25,
                                    TafseerList[surhaNumber - 1]
                                            .ayahs[ayahaNumber - 1]
                                            .toString()
                                            .length -
                                        1),
                            style: GoogleFonts.amiri(
                              fontSize: 18,
                              color: Colors.white,
                            ),
                          ),
                        ))
                      ],
                    ),
                 
                 SizedBox(height: MediaQuery.of(context).padding.bottom,)
                  ],
                ),
              ),
            ),
          );
        });
  }
}
