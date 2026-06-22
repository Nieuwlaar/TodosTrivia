import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  // Primary — steel blue from PPT theme1.xml accent1
  static const Color primary = Color(0xFF156082);
  static const Color primaryLight = Color(0xFF4A8BAD);
  static const Color primaryDark = Color(0xFF0E2841);

  // Accent — burnt orange from PPT accent2 (CTAs, coins, rewards)
  static const Color accent = Color(0xFFE97132);
  static const Color accentLight = Color(0xFFF4A46E);

  // Supporting accents (PPT accent3–6)
  static const Color forestGreen = Color(0xFF196B24);
  static const Color cyan = Color(0xFF0F9ED5);
  static const Color magenta = Color(0xFFA02B93);
  static const Color lime = Color(0xFF4EA72E);

  // Backgrounds — warmed near-white / near-black for cozy feel
  static const Color backgroundLight = Color(0xFFFFF8F0);
  static const Color backgroundDark = Color(0xFF1A2430);
  static const Color surfaceLight = Color(0xFFF3EEE6);
  static const Color surfaceDark = Color(0xFF25313F);

  // Feedback
  static const Color correct = Color(0xFF196B24); // PPT forestGreen
  static const Color incorrect = Color(0xFFD64545);
  static const Color coin = Color(0xFFE97132); // PPT accent2 doubles as coin color

  // Braincoin icon (kept from original design system)
  static const Color brainPink = Color(0xFFE891B9);

  // Progress bars
  static const Color progressBg = Color(0xFFE0D7CC);
  static const Color xpFill = Color(0xFF0F9ED5); // cyan — long-term progression
  static const Color coinFill = Color(0xFFE97132); // burnt orange — coin bar

  // Text
  static const Color textPrimaryLight = Color(0xFF0E2841);
  static const Color textSecondaryLight = Color(0xFF5C6F82);
  static const Color textPrimaryDark = Color(0xFFF3EEE6);
  static const Color textSecondaryDark = Color(0xFFA8B5C3);
}

ThemeData buildLightTheme() {
  return ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: Brightness.light,
      surface: AppColors.surfaceLight,
      secondary: AppColors.accent,
    ),
    scaffoldBackgroundColor: AppColors.backgroundLight,
    textTheme: GoogleFonts.nunitoTextTheme().copyWith(
      headlineLarge: GoogleFonts.quicksand(
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimaryLight,
      ),
      headlineMedium: GoogleFonts.quicksand(
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimaryLight,
      ),
      headlineSmall: GoogleFonts.quicksand(
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimaryLight,
      ),
      titleLarge: GoogleFonts.quicksand(
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimaryLight,
      ),
      titleMedium: GoogleFonts.quicksand(
        fontWeight: FontWeight.w500,
        color: AppColors.textPrimaryLight,
      ),
      bodyLarge: GoogleFonts.nunito(color: AppColors.textPrimaryLight),
      bodyMedium: GoogleFonts.nunito(color: AppColors.textPrimaryLight),
      bodySmall: GoogleFonts.nunito(color: AppColors.textSecondaryLight),
      labelLarge: GoogleFonts.quicksand(
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimaryLight,
      ),
    ),
    cardTheme: CardThemeData(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      shadowColor: AppColors.primary.withValues(alpha: 0.15),
      color: Colors.white,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      type: BottomNavigationBarType.fixed,
      selectedItemColor: AppColors.primary,
      unselectedItemColor: AppColors.textSecondaryLight,
      backgroundColor: Colors.white,
      elevation: 8,
    ),
  );
}

ThemeData buildDarkTheme() {
  return ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: Brightness.dark,
      surface: AppColors.surfaceDark,
      secondary: AppColors.accent,
    ),
    scaffoldBackgroundColor: AppColors.backgroundDark,
    textTheme: GoogleFonts.nunitoTextTheme(
      ThemeData.dark().textTheme,
    ).copyWith(
      headlineLarge: GoogleFonts.quicksand(
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimaryDark,
      ),
      headlineMedium: GoogleFonts.quicksand(
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimaryDark,
      ),
      headlineSmall: GoogleFonts.quicksand(
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimaryDark,
      ),
      titleLarge: GoogleFonts.quicksand(
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimaryDark,
      ),
      titleMedium: GoogleFonts.quicksand(
        fontWeight: FontWeight.w500,
        color: AppColors.textPrimaryDark,
      ),
      bodyLarge: GoogleFonts.nunito(color: AppColors.textPrimaryDark),
      bodyMedium: GoogleFonts.nunito(color: AppColors.textPrimaryDark),
      bodySmall: GoogleFonts.nunito(color: AppColors.textSecondaryDark),
      labelLarge: GoogleFonts.quicksand(
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimaryDark,
      ),
    ),
    cardTheme: CardThemeData(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      shadowColor: Colors.black26,
      color: AppColors.surfaceDark,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        backgroundColor: AppColors.primaryLight,
        foregroundColor: Colors.white,
      ),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      type: BottomNavigationBarType.fixed,
      selectedItemColor: AppColors.primaryLight,
      unselectedItemColor: AppColors.textSecondaryDark,
      backgroundColor: AppColors.surfaceDark,
      elevation: 8,
    ),
  );
}
