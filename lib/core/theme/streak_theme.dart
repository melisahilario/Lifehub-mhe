import 'package:flutter/material.dart';

const kAccent = Color(0xFF7C4DFF);
const kBg = Color(0xFF0A0A0A);
const kCard = Color(0xFF161616);
const kCardBorder = Color(0xFF262626);
const kMuted = Color(0xFF9E9E9E);

ThemeData streakTheme(Brightness b) {
  final dark = b == Brightness.dark;
  final scheme = ColorScheme.fromSeed(
    seedColor: kAccent,
    brightness: b,
    surface: dark ? kBg : Colors.white,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: dark ? kBg : Colors.white,
    cardTheme: CardTheme(
      color: dark ? kCard : Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: dark ? kCardBorder : Colors.black12),
      ),
    ),
    textTheme: const TextTheme(
      headlineMedium: TextStyle(fontWeight: FontWeight.w800, fontSize: 26),
      titleLarge: TextStyle(fontWeight: FontWeight.w800, fontSize: 20),
      titleMedium: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
      bodyMedium: TextStyle(fontSize: 14),
      bodySmall: TextStyle(fontSize: 12, color: kMuted),
    ),
  );
}
