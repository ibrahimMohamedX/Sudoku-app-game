import 'package:flutter/material.dart';
import 'package:sudoku/core/core.dart';

import '../../../../shared/theme/sudoku_design.dart';
import '../../../../shared/theme/sudoku_palette.dart';
import '../../../../shared/utils/time_format.dart';
import '../../../../shared/widgets/pill_button.dart';
import '../controller/game_result.dart';
import 'confetti_overlay.dart';
import '../../domain/stats/points_rules.dart';
import '../../../../shared/widgets/pop_in.dart';

class ResultOverlay extends StatelessWidget {
  const ResultOverlay({
    super.key,
    required this.result,
    required this.onAgain,
    required this.onHome,
    required this.points,
    this.onRevive,
  });

  final GameResult result;
  final VoidCallback onAgain;
  final VoidCallback onHome;
  final int points;
  final VoidCallback? onRevive;

  @override
  Widget build(BuildContext context) {
    final palette = SudokuPalette.of(context);
    final won = result.won;
    final accent = won ? palette.success : palette.error;
    return Stack(
      children: <Widget>[
        Positioned.fill(
          child: ColoredBox(
            color: (palette.isDark ? Colors.black : const Color(0xFF1F2547))
                .withValues(alpha: 0.55),
          ),
        ),
        if (won)
          Positioned.fill(child: ConfettiOverlay(colors: palette.confetti)),
        Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0.82, end: 1),
              duration: const Duration(milliseconds: 520),
              curve: Curves.easeOutBack,
              builder: (context, scale, child) {
                return Opacity(
                  opacity: scale.clamp(0.0, 1.0),
                  child: Transform.scale(scale: scale, child: child),
                );
              },
              child: Container(
                constraints: const BoxConstraints(maxWidth: 420),
                padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
                decoration: BoxDecoration(
                  color: palette.surface,
                  borderRadius: BorderRadius.circular(32),
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: palette.shadow,
                      blurRadius: 40,
                      offset: const Offset(0, 20),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Container(
                      width: 84,
                      height: 84,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: accent.withValues(alpha: 0.16),
                      ),
                      child: Icon(
                        won
                            ? Icons.emoji_events_rounded
                            : Icons.heart_broken_rounded,
                        size: 46,
                        color: won ? palette.saffron : accent,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      context.tr(
                        won ? 'sudoku.result.won' : 'sudoku.result.lost',
                      ),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w700,
                        color: palette.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      context.tr(
                        won ? 'sudoku.result.wonSub' : 'sudoku.result.lostSub',
                        args: <String, Object?>{
                          'level': context.tr(
                            'sudoku.level.${result.difficulty.name}',
                          ),
                        },
                      ),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        height: 1.45,
                        color: palette.textSecondary,
                      ),
                    ),
                    if (result.isNewBest) ...<Widget>[
                      const SizedBox(height: 14),
                      _Badge(
                        icon: Icons.bolt_rounded,
                        label: context.tr('sudoku.result.newBest'),
                        color: palette.saffron,
                      ),
                    ],
                    const SizedBox(height: 20),
                    Row(
                      children: <Widget>[
                        _Stat(
                          label: context.tr('sudoku.stat.time'),
                          value: TimeFormat.clock(result.seconds),
                        ),
                        _Stat(
                          label: context.tr('sudoku.stat.mistakes'),
                          value: '${result.mistakes}',
                        ),
                        _Stat(
                          label: context.tr('sudoku.stat.hints'),
                          value: '${result.hintsUsed}',
                        ),
                      ],
                    ),
                    if (won && result.streak > 1) ...<Widget>[
                      const SizedBox(height: 14),
                      _Badge(
                        icon: Icons.local_fire_department_rounded,
                        label: context.tr(
                          'sudoku.result.streak',
                          args: <String, Object?>{'n': result.streak},
                        ),
                        color: palette.error,
                      ),
                    ],
                    const SizedBox(height: 14),
                    if (won)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          for (var i = 0; i < 3; i++)
                            PopIn(
                              delay: i * 220,
                              child: Icon(
                                i < result.rating
                                    ? Icons.star_rounded
                                    : Icons.star_outline_rounded,
                                size: i == 1 ? 56 : 42,
                                color: palette.saffron,
                              ),
                            ),
                        ],
                      ),
                    _Badge(
                      icon: Icons.stars_rounded,
                      label: context.tr(
                        'sudoku.result.points',
                        args: <String, Object?>{
                          'n': result.pointsEarned,
                          'total': points,
                        },
                      ),
                      color: palette.error,
                    ),
                    const SizedBox(height: 24),
                    if (onRevive != null) ...<Widget>[
                      PillButton(
                        label: context.tr(
                          'sudoku.result.revive',
                          args: <String, Object?>{'n': PointsRules.reviveCost},
                        ),
                        icon: Icons.favorite_rounded,
                        onTap: onRevive!,
                        expand: true,
                      ),
                      const SizedBox(height: 10),
                    ],
                    PillButton(
                      label: context.tr('sudoku.result.again'),
                      icon: Icons.replay_rounded,
                      onTap: onAgain,
                      expand: true,
                    ),
                    const SizedBox(height: 10),
                    PillButton(
                      label: context.tr('sudoku.result.home'),
                      onTap: onHome,
                      tone: PillTone.soft,
                      expand: true,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final palette = SudokuPalette.of(context);
    return Expanded(
      child: Column(
        children: <Widget>[
          Text(
            value,
            style: TextStyle(
              fontFamily: SudokuDesign.latinFont,
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: palette.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(fontSize: 12, color: palette.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.icon, required this.label, required this.color});

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
