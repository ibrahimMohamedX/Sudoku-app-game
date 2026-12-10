import 'package:flutter/material.dart';

@immutable
class SudokuPalette {
  const SudokuPalette({
    required this.isDark,
    required this.backgroundTop,
    required this.backgroundBottom,
    required this.surface,
    required this.surfaceStrong,
    required this.cellBase,
    required this.cellAlt,
    required this.gridLine,
    required this.gridStrong,
    required this.related,
    required this.sameDigit,
    required this.selected,
    required this.selectedBorder,
    required this.given,
    required this.entered,
    required this.note,
    required this.error,
    required this.errorBg,
    required this.success,
    required this.accent,
    required this.onAccent,
    required this.saffron,
    required this.textPrimary,
    required this.textSecondary,
    required this.shadow,
    required this.confetti,
  });

  final bool isDark;
  final Color backgroundTop;
  final Color backgroundBottom;
  final Color surface;
  final Color surfaceStrong;
  final Color cellBase;
  final Color cellAlt;
  final Color gridLine;
  final Color gridStrong;
  final Color related;
  final Color sameDigit;
  final Color selected;
  final Color selectedBorder;
  final Color given;
  final Color entered;
  final Color note;
  final Color error;
  final Color errorBg;
  final Color success;
  final Color accent;
  final Color onAccent;
  final Color saffron;
  final Color textPrimary;
  final Color textSecondary;
  final Color shadow;
  final List<Color> confetti;

  static const SudokuPalette light = SudokuPalette(
    isDark: false,
    backgroundTop: Color(0xFFF8F3E9),
    backgroundBottom: Color(0xFFEBE3D0),
    surface: Color(0xFFFFFDF8),
    surfaceStrong: Color(0xFFF1EBDC),
    cellBase: Color(0xFFFFFDF8),
    cellAlt: Color(0xFFF7F2E6),
    gridLine: Color(0xFFDCD4C0),
    gridStrong: Color(0xFF2B3258),
    related: Color(0xFFE8EBF8),
    sameDigit: Color(0xFFFFE0A3),
    selected: Color(0xFFC8D1FF),
    selectedBorder: Color(0xFF4C5FD5),
    given: Color(0xFF1F2547),
    entered: Color(0xFF3B55D9),
    note: Color(0xFF7A82A6),
    error: Color(0xFFD93A4A),
    errorBg: Color(0xFFFCDDE0),
    success: Color(0xFF1E9E78),
    accent: Color(0xFF4C5FD5),
    onAccent: Color(0xFFFFFFFF),
    saffron: Color(0xFFF2A33A),
    textPrimary: Color(0xFF1F2547),
    textSecondary: Color(0xFF6B7194),
    shadow: Color(0x241F2547),
    confetti: <Color>[
      Color(0xFF4C5FD5),
      Color(0xFFF2A33A),
      Color(0xFF1E9E78),
      Color(0xFFE5586B),
      Color(0xFF8E6BE8),
    ],
  );

  static const SudokuPalette dark = SudokuPalette(
    isDark: true,
    backgroundTop: Color(0xFF151A38),
    backgroundBottom: Color(0xFF0B0E20),
    surface: Color(0xFF1C2248),
    surfaceStrong: Color(0xFF252C5C),
    cellBase: Color(0xFF1A2042),
    cellAlt: Color(0xFF161B3A),
    gridLine: Color(0xFF2E3768),
    gridStrong: Color(0xFF8E9BE8),
    related: Color(0xFF232B5E),
    sameDigit: Color(0xFF5E4B1C),
    selected: Color(0xFF34408F),
    selectedBorder: Color(0xFF9DADFF),
    given: Color(0xFFECEFFF),
    entered: Color(0xFF93A9FF),
    note: Color(0xFF8A93C6),
    error: Color(0xFFFF6B78),
    errorBg: Color(0xFF4D1F2D),
    success: Color(0xFF4FD1A5),
    accent: Color(0xFF93A9FF),
    onAccent: Color(0xFF0E1230),
    saffron: Color(0xFFFFB84D),
    textPrimary: Color(0xFFECEFFF),
    textSecondary: Color(0xFF98A0CF),
    shadow: Color(0x66000000),
    confetti: <Color>[
      Color(0xFF93A9FF),
      Color(0xFFFFB84D),
      Color(0xFF4FD1A5),
      Color(0xFFFF7A8C),
      Color(0xFFB79CFF),
    ],
  );

  static SudokuPalette of(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? dark : light;
  }

  LinearGradient get backgroundGradient {
    return LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: <Color>[backgroundTop, backgroundBottom],
    );
  }
}
