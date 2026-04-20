import 'package:flutter/material.dart';

class AppTheme {
  static const canvasColor = Color(0xFFF9F9F9);
  static const textColor = Color(0xFF1A1C1C);
  static const subtleTextColor = Color(0xFF777777);
  static const surfaceBorderColor = Color(0xFFF3F3F4);

  static ThemeData light() {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: canvasColor,
      colorScheme: ColorScheme.fromSeed(
        seedColor: Colors.black,
        brightness: Brightness.light,
      ).copyWith(surface: canvasColor),
      textTheme: const TextTheme(
        headlineMedium: TextStyle(
          fontFamily: 'Kanit',
          color: textColor,
          fontSize: 28,
          fontWeight: FontWeight.w700,
        ),
        headlineSmall: TextStyle(
          fontFamily: 'Kanit',
          color: textColor,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
        titleMedium: TextStyle(
          fontFamily: 'Kanit',
          color: textColor,
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
        bodyMedium: TextStyle(
          fontFamily: 'Manrope',
          color: textColor,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
        bodySmall: TextStyle(
          fontFamily: 'Manrope',
          color: subtleTextColor,
          fontSize: 11,
          fontWeight: FontWeight.w600,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}