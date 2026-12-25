import 'package:flutter/material.dart';

abstract final class C {
  static const ink = Color(0xFF0B1020);
  static const night = Color(0xFF141D35);
  static const nightLight = Color(0xFF24315A);
  static const wood = Color(0xFF3B1D1A);
  static const woodDark = Color(0xFF220F10);
  static const gold = Color(0xFFE9B949);
  static const goldLight = Color(0xFFFFE6A3);
  static const goldDark = Color(0xFF9A6A1C);
  static const cream = Color(0xFFF8EBCF);
  static const creamDark = Color(0xFFE3CC9E);
  static const crimson = Color(0xFFB3262E);
  static const green = Color(0xFF3E8E4B);
  static const muted = Color(0xFFB9B5C9);
}

abstract final class T {
  static const title = TextStyle(fontFamily: 'Playfair', fontWeight: FontWeight.w900, color: C.cream, height: 1.05);
  static const heading = TextStyle(fontFamily: 'Lilita', fontSize: 24, color: C.cream, height: 1.12, letterSpacing: .2);
  static const body = TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w700, fontSize: 17, color: C.cream, height: 1.35);
  static const small = TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w700, fontSize: 13, color: C.muted, height: 1.25);
  static const button = TextStyle(fontFamily: 'Lilita', fontSize: 20, color: Colors.white, height: 1.05, letterSpacing: .3);
  static const typed = TextStyle(fontFamily: 'Elite', fontSize: 15, color: Color(0xFF3A2A1E), height: 1.4);
  static const hand = TextStyle(fontFamily: 'Caveat', fontWeight: FontWeight.w700, fontSize: 24, color: Color(0xFF3A2A1E), height: 1.1);
}

ThemeData buildTheme() => ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: C.ink,
      colorScheme: ColorScheme.fromSeed(seedColor: C.gold, brightness: Brightness.dark),
      fontFamily: 'Nunito',
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
    );
