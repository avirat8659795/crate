import 'package:flutter/material.dart';

class CrateColors {
  static const background = Color(0xFF0B0C0F);
  static const surface = Color(0xFF14161C);
  static const surfaceHigh = Color(0xFF1C1F27);
  static const accent = Color(0xFFF05A36);
  static const textPrimary = Color(0xFFF5F2EB);
  static const textMuted = Color(0xFF8E8B84);
  static const divider = Color(0x14FFFFFF);
}

class CrateTheme {
  static ThemeData get dark {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: CrateColors.accent,
      brightness: Brightness.dark,
      surface: CrateColors.surface,
      primary: CrateColors.accent,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: CrateColors.background,
      canvasColor: CrateColors.background,
      cardColor: CrateColors.surface,
      dividerColor: CrateColors.divider,
      iconTheme: const IconThemeData(color: CrateColors.textPrimary),
      textTheme: const TextTheme(
        displayLarge: TextStyle(
          color: CrateColors.textPrimary,
          fontWeight: FontWeight.w700,
          letterSpacing: -1.5,
        ),
        displayMedium: TextStyle(
          color: CrateColors.textPrimary,
          fontWeight: FontWeight.w700,
          letterSpacing: -1,
        ),
        titleLarge: TextStyle(
          color: CrateColors.textPrimary,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.5,
        ),
        titleMedium: TextStyle(
          color: CrateColors.textPrimary,
          fontWeight: FontWeight.w600,
        ),
        bodyMedium: TextStyle(color: CrateColors.textPrimary),
        bodySmall: TextStyle(color: CrateColors.textMuted),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: CrateColors.accent,
          foregroundColor: Colors.white,
          minimumSize: const Size(0, 48),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: CrateColors.textPrimary,
          side: const BorderSide(color: Color(0x2BFFFFFF)),
          minimumSize: const Size(0, 48),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: CrateColors.surface,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        hintStyle: const TextStyle(color: CrateColors.textMuted, fontSize: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0x2BFFFFFF)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0x2BFFFFFF)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: CrateColors.accent, width: 2),
        ),
      ),
    );
  }
}
