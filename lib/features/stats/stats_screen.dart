import 'package:flutter/material.dart';
import 'package:sudoku/core/core.dart';

import '../../shared/theme/sudoku_design.dart';
import '../../shared/theme/sudoku_palette.dart';
import '../../shared/utils/time_format.dart';
import '../../shared/widgets/ambient_background.dart';
import '../../shared/widgets/press_scale.dart';
import '../game/domain/engine/sudoku_difficulty.dart';
import '../game/domain/stats/game_stats.dart';
import '../game/presentation/controller/game_controller.dart';
import 'progress_panel.dart';
import '../journey/journey_art.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = SudokuPalette.of(context);
    final controller = DevCore.locator<GameController>();
    return Scaffold(
      backgroundColor: palette.backgroundBottom,
      body: AmbientBackground(
        child: SafeArea(
          child: ListenableBuilder(
            listenable: controller,
            builder: (context, _) {
              final stats = controller.stats;
              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          PressScale(
                            onTap: () => context.popRoute(),
                            semanticLabel: context.tr('app.back'),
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
                              child: Icon(
                                Directionality.of(context) == TextDirection.rtl
                                    ? Icons.arrow_forward_rounded
                                    : Icons.arrow_back_rounded,
                                color: palette.textPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Text(
                            context.tr('sudoku.stats'),
                            style: TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.w700,
                              color: palette.textPrimary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      _Summary(stats: stats, palette: palette),
                      const SizedBox(height: 18),
                      ProgressPanel(controller: controller),
                      for (final difficulty in SudokuDifficulty.values)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _LevelCard(
                            difficulty: difficulty,
                            level: stats.of(difficulty),
                            palette: palette,
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.stats, required this.palette});

  final GameStats stats;
  final SudokuPalette palette;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        _Tile(
          icon: Icons.sports_esports_rounded,
          value: '${stats.totalPlayed}',
          label: context.tr('sudoku.stat.played'),
          palette: palette,
        ),
        const SizedBox(width: 10),
        _Tile(
          icon: Icons.emoji_events_rounded,
          value: '${stats.totalWon}',
          label: context.tr('sudoku.stat.won'),
          palette: palette,
        ),
        const SizedBox(width: 10),
        _Tile(
          icon: Icons.local_fire_department_rounded,
          value: '${stats.currentStreak}',
          label: context.tr('sudoku.stat.streak'),
          palette: palette,
        ),
        const SizedBox(width: 10),
        _Tile(
          icon: Icons.workspace_premium_rounded,
          value: '${stats.bestStreak}',
          label: context.tr('sudoku.stat.bestStreak'),
          palette: palette,
        ),
      ],
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.icon,
    required this.value,
    required this.label,
    required this.palette,
  });

  final IconData icon;
  final String value;
  final String label;
  final SudokuPalette palette;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: BorderRadius.circular(20),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: palette.shadow,
              blurRadius: 12,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          children: <Widget>[
            Icon(icon, size: 22, color: palette.saffron),
            const SizedBox(height: 8),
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
              maxLines: 2,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 10.5,
                height: 1.25,
                color: palette.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LevelCard extends StatelessWidget {
  const _LevelCard({
    required this.difficulty,
    required this.level,
    required this.palette,
  });

  final SudokuDifficulty difficulty;
  final LevelStats level;
  final SudokuPalette palette;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Color.alphaBlend(
          zoneColors[difficulty.index].$2.withValues(alpha: 0.2),
          palette.surface,
        ),
        border: Border.all(
          color: zoneColors[difficulty.index].$2,
          width: 2,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: palette.shadow,
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  context.tr('sudoku.level.${difficulty.name}'),
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: palette.textPrimary,
                  ),
                ),
              ),
              Text(
                '${(level.winRate * 100).round()}%',
                style: TextStyle(
                  fontFamily: SudokuDesign.latinFont,
                  fontWeight: FontWeight.w700,
                  color: palette.accent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: level.winRate),
              duration: const Duration(milliseconds: 800),
              curve: Curves.easeOutCubic,
              builder: (context, value, _) {
                return LinearProgressIndicator(
                  value: value,
                  minHeight: 8,
                  backgroundColor: palette.accent.withValues(alpha: 0.14),
                  color: palette.accent,
                );
              },
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: <Widget>[
              _Cell(
                label: context.tr('sudoku.stat.played'),
                value: '${level.played}',
                palette: palette,
              ),
              _Cell(
                label: context.tr('sudoku.stat.won'),
                value: '${level.won}',
                palette: palette,
              ),
              _Cell(
                label: context.tr('sudoku.stat.best'),
                value: level.bestSeconds == null
                    ? '--'
                    : TimeFormat.clock(level.bestSeconds!),
                palette: palette,
              ),
              _Cell(
                label: context.tr('sudoku.stat.average'),
                value: level.won == 0
                    ? '--'
                    : TimeFormat.clock(level.averageSeconds),
                palette: palette,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Cell extends StatelessWidget {
  const _Cell({
    required this.label,
    required this.value,
    required this.palette,
  });

  final String label;
  final String value;
  final SudokuPalette palette;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            value,
            style: TextStyle(
              fontFamily: SudokuDesign.latinFont,
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: palette.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(fontSize: 11.5, color: palette.textSecondary),
          ),
        ],
      ),
    );
  }
}
