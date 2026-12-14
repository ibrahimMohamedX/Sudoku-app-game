import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';
import 'package:sudoku/core/core.dart';

import '../../../../shared/theme/brand.dart';
import '../../../../shared/theme/sudoku_design.dart';
import '../../../../shared/utils/time_format.dart';
import '../../../../shared/widgets/press_scale.dart';
import '../../domain/session/game_state.dart';
import '../controller/game_controller.dart';

/// One bar instead of five floating objects: back, level, clock, lives and
/// settings share a single gradient surface in the icon's colours.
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

  /// Null on a journey level: the journey gives no way into settings.
  final VoidCallback? onSettings;

  @override
  Widget build(BuildContext context) {
    final showTimer = controller.settings.showTimer;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
      decoration: BoxDecoration(
        gradient: Brand.sweep,
        borderRadius: BorderRadius.circular(BrandShape.rLg),
        boxShadow: Brand.depth(),
      ),
      child: Row(
        children: <Widget>[
          _BarButton(
            icon: Directionality.of(context) == TextDirection.rtl
                ? Icons.arrow_forward_rounded
                : Icons.arrow_back_rounded,
            label: context.tr('app.back'),
            onTap: onBack,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: PressScale(
              onTap: controller.togglePause,
              semanticLabel: context.tr('sudoku.pause'),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      context
                          .tr('sudoku.level.${state.puzzle.difficulty.name}')
                          .toUpperCase(),
                      style: TextStyle(
                        fontFamily: SudokuDesign.latinFont,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1,
                        color: Colors.white.withValues(alpha: 0.95),
                        height: 1.2,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (showTimer)
                    ValueListenableBuilder<int>(
                      valueListenable: controller.seconds,
                      builder: (context, seconds, _) {
                        return Text(
                          TimeFormat.clock(seconds),
                          style: TextStyle(
                            fontFamily: SudokuDesign.latinFont,
                            fontSize: 19,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                            fontFeatures: const <FontFeature>[
                              FontFeature.tabularFigures(),
                            ],
                          ),
                        );
                      },
                    ),
                  if (showTimer) const SizedBox(width: 6),
                  Icon(
                    state.isPlaying
                        ? Icons.pause_rounded
                        : Icons.play_arrow_rounded,
                    size: 20,
                    color: Colors.white.withValues(alpha: 0.9),
                  ),
                ],
              ),
            ),
          ),
          _Mistakes(state: state),
          if (onSettings != null) ...<Widget>[
            const SizedBox(width: 4),
            _BarButton(
              icon: Icons.tune_rounded,
              label: context.tr('sudoku.settings'),
              onTap: onSettings!,
            ),
          ],
        ],
      ),
    );
  }
}

class _Mistakes extends StatelessWidget {
  const _Mistakes({required this.state});

  final GameState state;

  @override
  Widget build(BuildContext context) {
    final limit = state.maxMistakes;
    if (limit <= 0) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(
            Icons.heart_broken_rounded,
            size: 18,
            color: Colors.white.withValues(alpha: 0.9),
          ),
          const SizedBox(width: 4),
          Text(
            '${state.mistakes}',
            style: const TextStyle(
              fontFamily: SudokuDesign.latinFont,
              fontWeight: FontWeight.w700,
              color: Colors.white,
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
            padding: const EdgeInsets.symmetric(horizontal: 1),
            child: AnimatedSwitcher(
              duration: BrandMotion.slow,
              switchInCurve: Curves.easeOutBack,
              transitionBuilder: (child, animation) {
                return ScaleTransition(scale: animation, child: child);
              },
              child: Icon(
                i < state.mistakes
                    ? Icons.favorite_border_rounded
                    : Icons.favorite_rounded,
                key: ValueKey<bool>(i < state.mistakes),
                size: 17,
                color: i < state.mistakes
                    ? Colors.white.withValues(alpha: 0.35)
                    : Brand.yellow,
              ),
            ),
          ),
      ],
    );
  }
}

class _BarButton extends StatelessWidget {
  const _BarButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PressScale(
      onTap: onTap,
      semanticLabel: label,
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.18),
          borderRadius: BorderRadius.circular(BrandShape.rSm),
        ),
        child: Icon(icon, size: 20, color: Colors.white),
      ),
    );
  }
}
