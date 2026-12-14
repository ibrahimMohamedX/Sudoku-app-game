import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';

import '../../../../shared/theme/brand.dart';
import '../../../../shared/theme/sudoku_design.dart';
import '../../../../shared/theme/sudoku_palette.dart';
import '../../../../shared/widgets/press_scale.dart';
import '../../domain/session/game_state.dart';

/// Nine plain white keys. No rainbow: the digit is ink, the remaining count is
/// a quiet number under it, and colour appears only on the key that matches
/// the selected cell.
class NumberPad extends StatelessWidget {
  const NumberPad({super.key, required this.state, required this.onDigit});

  final GameState state;
  final ValueChanged<int> onDigit;

  @override
  Widget build(BuildContext context) {
    final palette = SudokuPalette.of(context);
    final selectedValue = state.selected >= 0
        ? state.values[state.selected]
        : 0;
    return Row(
      children: <Widget>[
        for (var digit = 1; digit <= 9; digit++)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: _PadKey(
                digit: digit,
                remaining: 9 - state.correctCount(digit),
                notesMode: state.notesMode,
                active: selectedValue == digit,
                enabled: state.isPlaying,
                palette: palette,
                onTap: () => onDigit(digit),
              ),
            ),
          ),
      ],
    );
  }
}

class _PadKey extends StatelessWidget {
  const _PadKey({
    required this.digit,
    required this.remaining,
    required this.notesMode,
    required this.active,
    required this.enabled,
    required this.palette,
    required this.onTap,
  });

  final int digit;
  final int remaining;
  final bool notesMode;
  final bool active;
  final bool enabled;
  final SudokuPalette palette;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final complete = remaining <= 0;
    final usable = enabled && !complete;
    final hairline = Brand.hairlineFor(palette.isDark);
    final digitColor = active ? palette.onAccent : palette.textPrimary;
    final countColor = active
        ? palette.onAccent.withValues(alpha: 0.85)
        : palette.isDark
        ? palette.textSecondary
        : palette.textSecondary.withValues(alpha: 0.7);
    return PressScale(
      onTap: usable ? onTap : null,
      semanticLabel: '$digit',
      scale: 0.92,
      child: AnimatedOpacity(
        duration: BrandMotion.slow,
        opacity: complete ? 0.28 : 1,
        child: AnimatedContainer(
          duration: BrandMotion.base,
          curve: BrandMotion.enter,
          height: 58,
          decoration: BoxDecoration(
            color: active ? null : palette.surface,
            gradient: active ? Brand.sweep : null,
            borderRadius: BorderRadius.circular(BrandShape.rSm),
            border: Border.all(
              color: active
                  ? Colors.transparent
                  : notesMode
                  ? palette.accent.withValues(alpha: 0.45)
                  : hairline,
              width: 1,
            ),
            boxShadow: active
                ? <BoxShadow>[
                    BoxShadow(
                      color: Brand.indigo.withValues(alpha: 0.35),
                      offset: const Offset(0, 3),
                      blurRadius: 10,
                    ),
                  ]
                : Brand.lift(),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              AnimatedDefaultTextStyle(
                duration: BrandMotion.base,
                style: TextStyle(
                  fontFamily: SudokuDesign.latinFont,
                  fontSize: notesMode ? 20 : 25,
                  fontWeight: FontWeight.w600,
                  color: digitColor,
                  height: 1.1,
                  fontFeatures: const <FontFeature>[
                    FontFeature.tabularFigures(),
                  ],
                ),
                child: Text('$digit'),
              ),
              if (!complete)
                Text(
                  '$remaining',
                  style: TextStyle(
                    fontFamily: SudokuDesign.latinFont,
                    fontSize: palette.isDark ? 11 : 10,
                    fontWeight: FontWeight.w500,
                    color: countColor,
                    height: 1.2,
                    fontFeatures: const <FontFeature>[
                      FontFeature.tabularFigures(),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
