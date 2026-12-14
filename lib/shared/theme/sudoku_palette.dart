import 'package:flutter/material.dart';

import 'brand.dart';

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

  /// Light: a cool blue-tinted canvas from the icon, white paper, ink type,
  /// and the icon's blue as the only accent. All 81 cells are the same white;
  /// the blocks are drawn with lines, never with a tint.
  static const SudokuPalette light = SudokuPalette(
    isDark: false,
    backgroundTop: Brand.canvasTop,
    backgroundBottom: Brand.canvasBottom,
    surface: Brand.paper,
    surfaceStrong: Color(0xFFF1F5FF),
    cellBase: Brand.paper,
    cellAlt: Brand.paper,
    gridLine: Color(0x170B1145),
    gridStrong: Brand.ink,
    related: Color(0x0D0375FD),
    sameDigit: Color(0x240375FD),
    selected: Color(0x1A0375FD),
    selectedBorder: Brand.blue,
    given: Brand.ink,
    entered: Brand.indigo,
    note: Color(0xFF3E4677),
    error: Brand.error,
    errorBg: Color(0xFFFDECE8),
    success: Brand.success,
    accent: Brand.blue,
    onAccent: Brand.paper,
    saffron: Brand.yellow,
    textPrimary: Brand.ink,
    textSecondary: Brand.inkSoft,
    shadow: Color(0x1A0B1145),
    confetti: <Color>[
      Brand.blue,
      Brand.violet,
      Brand.yellow,
      Brand.orange,
      Brand.cyan,
    ],
  );

  /// Dark: the icon's navy, same structure, same accent hues lifted for
  /// contrast. The board stays neutral here too.
  static const SudokuPalette dark = SudokuPalette(
    isDark: true,
    backgroundTop: Color(0xFF070B33),
    backgroundBottom: Color(0xFF04061F),
    surface: Brand.surfaceDark,
    surfaceStrong: Color(0xFF1B2559),
    cellBase: Brand.paperDark,
    cellAlt: Brand.paperDark,
    gridLine: Color(0x6632437E),
    gridStrong: Color(0xFF9DAEF0),
    related: Color(0x1F6FA8FF),
    sameDigit: Color(0x3A2C74E0),
    selected: Color(0x3A2B4FA0),
    selectedBorder: Color(0xFF7FB4FF),
    given: Brand.textDark,
    entered: Color(0xFFA8BDFF),
    note: Color(0xFFC0C9F2),
    error: Color(0xFFFF7A6A),
    errorBg: Color(0xFF4A1420),
    success: Color(0xFF34D3A6),
    accent: Color(0xFF4E9BFF),
    onAccent: Brand.paper,
    saffron: Color(0xFFFFD24A),
    textPrimary: Brand.textDark,
    textSecondary: Brand.textDarkSoft,
    shadow: Color(0x66000000),
    confetti: <Color>[
      Color(0xFF4E9BFF),
      Color(0xFFA66BFF),
      Color(0xFFFFD24A),
      Color(0xFFFF7A4D),
      Color(0xFF5BD8FF),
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
