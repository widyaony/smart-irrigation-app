
import 'package:flutter/material.dart';

class AppTheme {
  // Warna utama: Moss
  static const Color primaryGreen = Color(0xFF2E6B4E);

  // Warna aksen: Coral
  static const Color accentCoral = Color(0xFFF26B4D);

  // Warna latar belakang
  static const Color backgroundColor = Color(0xFFF7F8F5);

  // Warna teks
  static const Color textColor = Color(0xFF252B26);

  // Warna teks sekunder
  static const Color secondaryTextColor = Color(0xFF6B756C);

  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: backgroundColor,

    colorScheme: ColorScheme.fromSeed(
      seedColor: primaryGreen,
      brightness: Brightness.light,
    ).copyWith(
      primary: primaryGreen,
      secondary: accentCoral,
      tertiary: accentCoral,
    ),

    appBarTheme: const AppBarTheme(
      backgroundColor: backgroundColor,
      foregroundColor: textColor,
      elevation: 0,
    ),

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: primaryGreen,
        foregroundColor: Colors.white,
      ),
    ),

    textTheme: const TextTheme(
      headlineMedium: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w600,
        color: textColor,
      ),

      titleMedium: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w500,
        color: textColor,
      ),

      bodyMedium: TextStyle(
        fontSize: 14,
        color: textColor,
      ),

      bodySmall: TextStyle(
        fontSize: 12,
        color: secondaryTextColor,
      ),
    ),
  );
}
