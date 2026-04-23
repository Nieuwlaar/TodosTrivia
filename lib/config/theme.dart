import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  // Primary warm tones
  static const Color primary = Color(0xFFE8985E);
  static const Color primaryLight = Color(0xFFF5C396);
  static const Color primaryDark = Color(0xFFB86B3A);

  // Backgrounds
  static const Color backgroundLight = Color(0xFFFFF8F0);
  static const Color backgroundDark = Color(0xFF2C2418);
  static const Color surfaceLight = Color(0xFFFFF1E6);
  static const Color surfaceDark = Color(0xFF3E3226);

  // Feedback
  static const Color correct = Color(0xFF7BC67E);
  static const Color incorrect = Color(0xFFE88B8B);
  static const Color coin = Color(0xFFFFD54F);

  // Braincoin icon
  static const Color brainPink = Color(0xFFE891B9);

  // Progress
  static const Color progressBg = Color(0xFFE8DDD0);
  static const Color progressFill = Color(0xFF7BC67E);

  // Text
  static const Color textPrimaryLight = Color(0xFF3E2C1C);
  static const Color textSecondaryLight = Color(0xFF8B7355);
  static const Color textPrimaryDark = Color(0xFFF5E6D3);
  static const Color textSecondaryDark = Color(0xFFBFA98A);
}

ThemeData buildLightTheme() {
  return ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: Brightness.light,
      surface: AppColors.surfaceLight,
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
      ),
    ),
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      type: BottomNavigationBarType.fixed,
      selectedItemColor: AppColors.primaryLight,
      unselectedItemColor: AppColors.textSecondaryDark,
      backgroundColor: AppColors.surfaceDark,
      elevation: 8,
    ),
  );
}
