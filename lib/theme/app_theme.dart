import 'package:flutter/material.dart';

/// Charte graphique PawCare : tons doux beige, marron chaleureux et vert sauge.
class AppTheme {
  AppTheme._();

  // Palette principale
  static const Color creamBackground = Color(0xFFF6F1EA);
  static const Color warmSurface = Color(0xFFFFFBF6);
  static const Color beigeCard = Color(0xFFEDE4D8);
  static const Color warmBrown = Color(0xFF7A5C43);
  static const Color deepBrown = Color(0xFF4A3525);
  static const Color sageGreen = Color(0xFF7D9471);
  static const Color softSage = Color(0xFFE3EBDD);
  static const Color terracotta = Color(0xFFC96A4B);
  static const Color mutedText = Color(0xFF75685D);

  // Palette mode sombre
  static const Color darkBackground = Color(0xFF1F1B18);
  static const Color darkSurface = Color(0xFF2B2520);
  static const Color darkCard = Color(0xFF362E28);

  static ThemeData get lightTheme {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: warmBrown,
      brightness: Brightness.light,
      primary: warmBrown,
      onPrimary: Colors.white,
      secondary: sageGreen,
      onSecondary: Colors.white,
      surface: warmSurface,
      onSurface: deepBrown,
      error: terracotta,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: creamBackground,
      appBarTheme: const AppBarTheme(
        backgroundColor: creamBackground,
        foregroundColor: deepBrown,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: deepBrown,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
      ),
      cardTheme: CardThemeData(
        color: warmSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: beigeCard, width: 1),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: warmBrown,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: warmBrown,
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: warmSurface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: beigeCard),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: beigeCard),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: sageGreen, width: 1.6),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: beigeCard,
        selectedColor: sageGreen,
        labelStyle: const TextStyle(
          color: deepBrown,
          fontWeight: FontWeight.w500,
        ),
        secondaryLabelStyle: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        side: BorderSide.none,
      ),
    );
  }

  static ThemeData get darkTheme {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: sageGreen,
      brightness: Brightness.dark,
      primary: const Color(0xFFC5A88D),
      onPrimary: darkBackground,
      secondary: sageGreen,
      onSecondary: Colors.white,
      surface: darkSurface,
      onSurface: const Color(0xFFF3ECE4),
      error: terracotta,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: darkBackground,
      appBarTheme: const AppBarTheme(
        backgroundColor: darkBackground,
        foregroundColor: Color(0xFFF3ECE4),
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: darkSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: darkCard, width: 1),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: sageGreen,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: darkSurface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: darkCard),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: darkCard),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: sageGreen, width: 1.6),
        ),
      ),
    );
  }
}
