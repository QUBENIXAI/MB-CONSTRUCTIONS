import 'package:flutter/material.dart';

class AppTheme {
  static const Color creamBg = Color(0xFFF9F6F0);
  static const Color primaryOrange = Color(0xFFE85D1A);
  static const Color softOrangeBg = Color(0xFFFDF0E9);
  static const Color darkInk = Color(0xFF1E1E1E);
  static const Color mutedInk = Color(0xFF7A756E);

  // Pastel card surfaces from design reference
  static const Color pastelLavender = Color(0xFFF5EBFF);
  static const Color pastelBlue = Color(0xFFEAF4FF);
  static const Color pastelPeach = Color(0xFFFDEEEB);
  static const Color pastelMint = Color(0xFFEAF7EE);
  static const Color pastelAmber = Color(0xFFFEF3C7);

  static const Color gaugeGreen = Color(0xFF22C55E);
  static const Color successGreen = gaugeGreen;
  static const Color primaryTeal = primaryOrange;
  static const Color gaugeRed = Color(0xFFDC2626);
  static const Color gaugePurple = Color(0xFFA855F7);

  static ThemeData light() {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryOrange,
        primary: primaryOrange,
        surface: creamBg,
        brightness: Brightness.light,
      ),
      scaffoldBackgroundColor: creamBg,
      appBarTheme: const AppBarTheme(
        backgroundColor: creamBg,
        foregroundColor: darkInk,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryOrange,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(56),
          elevation: 0,
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: darkInk,
          minimumSize: const Size.fromHeight(56),
          side: const BorderSide(color: Color(0xFFE5E0D8)),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFFE5E0D8)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFFE5E0D8)),
        ),
        filled: true,
        fillColor: Colors.white,
      ),
    );
  }
}
