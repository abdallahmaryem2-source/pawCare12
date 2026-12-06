import 'package:flutter/material.dart';

/// Palette PawCare : crème, brun chaleureux et vert sauge.
class AppTheme {
  AppTheme._();

  static const Color creamBackground = Color(0xFFF6F1EA);
  static const Color warmSurface = Color(0xFFFFFBF6);
  static const Color beigeCard = Color(0xFFEDE4D8);
  static const Color warmBrown = Color(0xFF7A5C43);
  static const Color deepBrown = Color(0xFF4A3525);
  static const Color sageGreen = Color(0xFF7D9471);
  static const Color softSage = Color(0xFFE3EBDD);
  static const Color terracotta = Color(0xFFC96A4B);
  static const Color mutedText = Color(0xFF75685D);
  static const Color darkBackground = Color(0xFF1F1B18);
  static const Color darkSurface = Color(0xFF2B2520);
  static const Color darkCard = Color(0xFF362E28);

  static ThemeData get lightTheme {
    final scheme = ColorScheme.fromSeed(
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
    return _buildTheme(
      scheme: scheme,
      background: creamBackground,
      card: warmSurface,
      border: beigeCard,
      appBar: creamBackground,
      onAppBar: deepBrown,
      button: warmBrown,
      onButton: Colors.white,
      input: warmSurface,
      dark: false,
    );
  }

  static ThemeData get darkTheme {
    final scheme = ColorScheme.fromSeed(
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
    return _buildTheme(
      scheme: scheme,
      background: darkBackground,
      card: darkSurface,
      border: darkCard,
      appBar: darkBackground,
      onAppBar: const Color(0xFFF3ECE4),
      button: sageGreen,
      onButton: Colors.white,
      input: darkSurface,
      dark: true,
    );
  }

  static ThemeData _buildTheme({
    required ColorScheme scheme,
    required Color background,
    required Color card,
    required Color border,
    required Color appBar,
    required Color onAppBar,
    required Color button,
    required Color onButton,
    required Color input,
    required bool dark,
  }) {
    final rounded = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(20),
      side: BorderSide(color: border),
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      visualDensity: VisualDensity.standard,
      appBarTheme: AppBarTheme(
        backgroundColor: appBar,
        foregroundColor: onAppBar,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 1,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: onAppBar,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
      ),
      cardTheme: CardThemeData(
        color: card,
        elevation: dark ? 0 : 1,
        shadowColor: deepBrown.withValues(alpha: 0.06),
        surfaceTintColor: Colors.transparent,
        margin: EdgeInsets.zero,
        shape: rounded,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: button,
          foregroundColor: onButton,
          elevation: 0,
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(46, 46),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: scheme.primary,
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: input,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(color: scheme.secondary, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(color: scheme.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(color: scheme.error, width: 1.6),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: dark ? darkCard : beigeCard,
        selectedColor: scheme.primary,
        labelStyle: TextStyle(
          color: dark ? scheme.onSurface : deepBrown,
          fontWeight: FontWeight.w600,
        ),
        secondaryLabelStyle: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        side: BorderSide.none,
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 72,
        backgroundColor: card,
        indicatorColor: dark ? const Color(0xFF4E6348) : softSage,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            fontSize: 11,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w500,
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      dividerTheme: DividerThemeData(
        color: border.withValues(alpha: 0.7),
        space: 1,
      ),
    );
  }
}
