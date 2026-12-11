import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';
import 'package:sudoku/core/core.dart';

import '../../../../shared/theme/sudoku_design.dart';
import '../../../../shared/theme/sudoku_palette.dart';
import '../../../../shared/utils/time_format.dart';
import '../../../../shared/widgets/press_scale.dart';
import '../../domain/session/game_state.dart';
import '../controller/game_controller.dart';

class GameHeader extends StatelessWidget {
  const GameHeader({
    super.key,
    required this.controller,
    required this.state,
    required this.onBack,
    required this.onSettings,
  });

  final GameController controller;
  final GameState state;
  final VoidCallback onBack;
  final VoidCallback onSettings;

  @override
  Widget build(BuildContext context) {
    final palette = SudokuPalette.of(context);
    final showTimer = controller.settings.showTimer;
    return Row(
      children: <Widget>[
        _RoundButton(
          icon: Directionality.of(context) == TextDirection.rtl
              ? Icons.arrow_forward_rounded
              : Icons.arrow_back_rounded,
          label: context.tr('app.back'),
          onTap: onBack,
        ),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                context.tr('sudoku.level.${state.puzzle.difficulty.name}'),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.6,
                  color: palette.accent,
                ),
              ),
              const SizedBox(height: 2),
              PressScale(
                onTap: controller.togglePause,
                semanticLabel: context.tr('sudoku.pause'),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: palette.surface,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: palette.shadow,
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      if (showTimer)
                        ValueListenableBuilder<int>(
                          valueListenable: controller.seconds,
                          builder: (context, seconds, _) {
                            return Text(
                              TimeFormat.clock(seconds),
                              style: TextStyle(
                                fontFamily: SudokuDesign.latinFont,
                                fontSize: 20,
                                fontWeight: FontWeight.w600,
                                color: palette.textPrimary,
                                fontFeatures: const <FontFeature>[
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            );
                          },
                        ),
                      if (showTimer) const SizedBox(width: 8),
                      Icon(
                        state.isPlaying
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                        size: 22,
                        color: palette.accent,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        _Mistakes(state: state, palette: palette),
        const SizedBox(width: 8),
        _RoundButton(
          icon: Icons.tune_rounded,
          label: context.tr('sudoku.settings'),
          onTap: onSettings,
        ),
      ],
    );
  }
}

class _Mistakes extends StatelessWidget {
  const _Mistakes({required this.state, required this.palette});

  final GameState state;
  final SudokuPalette palette;

  @override
  Widget build(BuildContext context) {
    final limit = state.maxMistakes;
    if (limit <= 0) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(Icons.heart_broken_rounded, size: 20, color: palette.error),
          const SizedBox(width: 4),
          Text(
            '${state.mistakes}',
            style: TextStyle(
              fontFamily: SudokuDesign.latinFont,
              fontWeight: FontWeight.w600,
              color: palette.textPrimary,
            ),
          ),
        ],
      );
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        for (var i = 0; i < limit; i++)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 1.5),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 320),
              switchInCurve: Curves.easeOutBack,
              transitionBuilder: (child, animation) {
                return ScaleTransition(scale: animation, child: child);
              },
              child: Icon(
                i < state.mistakes
                    ? Icons.favorite_border_rounded
                    : Icons.favorite_rounded,
                key: ValueKey<bool>(i < state.mistakes),
                size: 20,
                color: i < state.mistakes
                    ? palette.textSecondary.withValues(alpha: 0.6)
                    : palette.error,
              ),
            ),
          ),
      ],
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = SudokuPalette.of(context);
    return PressScale(
      onTap: onTap,
      semanticLabel: label,
      child: Container(
        width: 46,
        height: 46,
        decoration: BoxDecoration(
          color: palette.surface,
          shape: BoxShape.circle,
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: palette.shadow,
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Icon(icon, size: 22, color: palette.textPrimary),
      ),
    );
  }
}
