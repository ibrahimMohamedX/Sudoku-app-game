import 'package:flutter/material.dart';

import '../../../../shared/theme/sudoku_design.dart';
import '../../../../shared/theme/sudoku_palette.dart';
import '../../../../shared/widgets/press_scale.dart';
import '../../domain/session/game_state.dart';
import '../../../journey/journey_art.dart';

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
    final (_, land, deep) = zoneColors[(digit - 1) % 4];
    final background = active ? deep : land;
    const foreground = Colors.white;
    return PressScale(
      onTap: usable ? onTap : null,
      semanticLabel: '$digit',
      scale: 0.9,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 260),
        opacity: complete ? 0.25 : 1,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          height: 64,
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: notesMode && !active
                  ? palette.accent.withValues(alpha: 0.55)
                  : Colors.transparent,
              width: 1.5,
            ),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: deep,
                offset: Offset(0, active ? 2 : 6),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 200),
                style: TextStyle(
                  fontFamily: SudokuDesign.latinFont,
                  fontSize: notesMode ? 21 : 27,
                  fontWeight: FontWeight.w600,
                  color: foreground,
                  height: 1.1,
                ),
                child: Text('$digit'),
              ),
              if (!complete)
                Text(
                  '$remaining',
                  style: TextStyle(
                    fontFamily: SudokuDesign.latinFont,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w500,
                    color: foreground.withValues(alpha: 0.55),
                    height: 1.2,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
