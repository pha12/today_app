import 'package:flutter/material.dart';

class TodayTheme {
  static ThemeData light() {
    const primary = Color(0xFFFFC107); // amber/gold
    const accent = Color(0xFF8B0121); // deep red
    const bg = Color(0xFFF8F8F8);

    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primary,
        primary: primary,
        secondary: accent,
        tertiary: Colors.black87,
        background: bg,
      ),
      scaffoldBackgroundColor: bg,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        selectedItemColor: accent,
        unselectedItemColor: Colors.black54,
        showUnselectedLabels: true,
      ),
      chipTheme: ChipThemeData(
        selectedColor: accent.withOpacity(.1),
        labelStyle: const TextStyle(fontWeight: FontWeight.w600),
        side: const BorderSide(color: Colors.black12),
      ),
      textTheme: const TextTheme(
        titleLarge: TextStyle(fontWeight: FontWeight.bold, color: Colors.black87),
        titleMedium: TextStyle(fontWeight: FontWeight.w600, color: Colors.black87),
        bodyMedium: TextStyle(color: Colors.black87),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: accent,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        elevation: 1,
        margin: const EdgeInsets.all(6),
      ),
    );
  }
}

