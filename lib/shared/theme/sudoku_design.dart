import 'package:flutter/material.dart';
import 'package:sudoku/core/core.dart';

abstract final class SudokuDesign {
  static const String latinFont = 'Poppins';
  static const String arabicFont = 'IBMPlexSansArabic';

  static AppDesign build() {
    return AppDesign(
      primary: const Color(0xFF4C5FD5),
      secondary: const Color(0xFFF2A33A),
      darkPalette: AppPalette.dark(
        primary: const Color(0xFF93A9FF),
        secondary: const Color(0xFFFFB84D),
      ),
      typography: const AppTypography(
        latinFamily: latinFont,
        arabicFamily: arabicFont,
      ),
    );
  }

  static String fontFor(Locale locale) {
    return locale.languageCode == 'ar' ? arabicFont : latinFont;
  }
}
