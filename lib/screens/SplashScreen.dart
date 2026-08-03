// ignore_for_file: file_names, use_build_context_synchronously, use_full_hex_values_for_flutter_colors, no_leading_underscores_for_local_identifiers

import 'dart:async';

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:islamic/constant.dart';
import 'package:islamic/screens/home.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _navigationTimer;

  @override
  void initState() {
    super.initState();

    setState(() {
      _check();
    });
    _navigatetohome();
  }

  @override
  void dispose() {
    _navigationTimer?.cancel();
    super.dispose();
  }

  @override
  void dispose() {
    _navigationTimer?.cancel();
    super.dispose();
  }

  _check() async {
    setState(() {});
    SharedPreferences prefs = await SharedPreferences.getInstance();
    bool _isDark = (prefs.getBool('isDark') ?? true);

    if (_isDark) {
      setState(() {
        colorBMode = const Color.fromARGB(255, 31, 31, 33);
        colorWMode = Colors.white;
        colorSpMode = kPrimaryColor;
        colorBSpMode = const Color(0xfffbde1e5);
        iconMOde = const Icon(Icons.dark_mode_outlined, color: Colors.white);
      });
    } else {
      setState(() {
        colorWMode = const Color.fromARGB(255, 31, 31, 33);
        colorBMode = Colors.white;
        colorSpMode = const Color(0xfffbde1e5);
        colorBSpMode = colorWMode;
        iconMOde = const Icon(Icons.light_mode_outlined, color: Colors.white);
      });
    }
    setState(() {});
  }

  void _navigatetohome() {
    _navigationTimer = Timer(const Duration(milliseconds: 2000), () {
      if (!mounted) {
        return;
      }
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const HomeScreen()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          children: [
            Expanded(child: _getlogo()),
            const SizedBox(height: 20, width: 20),
            const SizedBox(height: 20, width: 20),
            Text('By AHMED SAMEER', style: TextStyle(color: colorSpMode)),
            const SizedBox(height: 20),
          ],
        ),
      ),
      backgroundColor: kPrimaryColor,
    );
  }
}

Widget _getlogo() {
  return Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [SvgPicture.asset('assets/svgs/splash.svg')],
  );
}
