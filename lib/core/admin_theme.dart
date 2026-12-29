import 'package:flutter/material.dart';

class AdminTheme {
  static const Color bg = Color(0xFF000000);
  static const Color card = Color(0xFF1A1A1A);
  static const Color orange = Color(0xFFFF6B2C);
  static const Color darkBrown = Color(0xFF3A1F0D);
  static const Color gold = Color(0xFFFFB020);

  static ThemeData build() {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: bg,
      primaryColor: orange,
      fontFamily: 'Roboto',
      colorScheme: const ColorScheme.dark(
        primary: orange,
        secondary: gold,
        surface: card,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: bg,
        elevation: 0,
        iconTheme: IconThemeData(color: Colors.white),
      ),
    );
  }
}