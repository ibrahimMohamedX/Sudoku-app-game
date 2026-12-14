import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';
import 'package:sudoku/core/core.dart';

import '../../shared/theme/brand.dart';
import '../../shared/theme/sudoku_palette.dart';
import '../../shared/widgets/ambient_background.dart';
import '../../shared/widgets/brand_header.dart';
import '../../shared/widgets/logo_mark.dart';
import '../../shared/widgets/pop_in.dart';
import '../../shared/utils/time_format.dart';
import '../game/domain/engine/sudoku_difficulty.dart';
import '../game/domain/stats/game_stats.dart';
import '../game/presentation/controller/game_controller.dart';
import '../stats/progress_panel.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = SudokuPalette.of(context);
    final controller = DevCore.locator<GameController>();
    final stars = controller.journeyStars.fold<int>(0, (t, s) => t + s);
    return Scaffold(
      backgroundColor: palette.backgroundBottom,
      appBar: BrandAppBar(title: context.tr('sudoku.profile')),
      body: AmbientBackground(
        child: ListenableBuilder(
          listenable: controller,
          builder: (context, _) => Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: <Widget>[
                  const Center(child: PopIn(child: LogoMark())),
                  const SizedBox(height: 18),
                  Text(
                    context.tr(
                      'sudoku.profile.journey',
                      args: <String, Object?>{
                        'stars': stars,
                        'dailies': controller.stats.dailyDone.length,
                      },
                    ),
                    textAlign: TextAlign.center,
                    style: TextStyle(color: palette.textSecondary),
                  ),
                  const SizedBox(height: 18),
                  ProgressPanel(controller: controller, profile: true),
                  const SizedBox(height: 16),
                  _BestTimes(controller: controller, palette: palette),
                  const SizedBox(height: 16),
                  Row(
                    children: <Widget>[
                      _Tile(
                        icon: Icons.stars_rounded,
                        value: '${controller.points}',
                        label: context.tr('sudoku.profile.points'),
                        palette: palette,
                      ),
                      const SizedBox(width: 10),
                      _Tile(
                        icon: Icons.explore_rounded,
                        value: '$stars',
                        label: context.tr('sudoku.profile.stars'),
                        palette: palette,
                      ),
                      const SizedBox(width: 10),
                      _Tile(
                        icon: Icons.calendar_month_rounded,
                        value: '${controller.stats.dailyDone.length}',
                        label: context.tr('sudoku.profile.dailies'),
                        palette: palette,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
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
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: BorderRadius.circular(BrandShape.rMd),
          border: Border.all(color: Brand.hairlineFor(palette.isDark)),
          boxShadow: Brand.lift(),
        ),
        child: Column(
          children: <Widget>[
            Icon(icon, size: 18, color: palette.accent),
            const SizedBox(height: 6),
            Text(
              value,
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w700,
                color: palette.textPrimary,
              ),
            ),
            Text(
              label,
              style: TextStyle(fontSize: 11.5, color: palette.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

class _BestTimes extends StatelessWidget {
  const _BestTimes({required this.controller, required this.palette});

  final GameController controller;
  final SudokuPalette palette;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(BrandShape.rLg),
        border: Border.all(color: Brand.hairlineFor(palette.isDark)),
        boxShadow: Brand.lift(),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            context.tr('sudoku.profile.bestTimes'),
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: palette.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: <Widget>[
              const SizedBox(width: 20),
              const Spacer(),
              Text(
                context.tr('sudoku.profile.played'),
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.3,
                  color: palette.textSecondary,
                ),
              ),
              const SizedBox(width: 14),
              SizedBox(
                width: 58,
                child: Text(
                  context.tr('sudoku.profile.best'),
                  textAlign: TextAlign.end,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.3,
                    color: palette.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          for (final difficulty in SudokuDifficulty.values)
            _BestRow(
              difficulty: difficulty,
              level: controller.stats.of(difficulty),
              palette: palette,
            ),
        ],
      ),
    );
  }
}

class _BestRow extends StatelessWidget {
  const _BestRow({
    required this.difficulty,
    required this.level,
    required this.palette,
  });

  final SudokuDifficulty difficulty;
  final LevelStats level;
  final SudokuPalette palette;

  @override
  Widget build(BuildContext context) {
    final best = level.bestSeconds;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: <Widget>[
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              gradient: Brand.sweep,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              context.tr('sudoku.level.${difficulty.name}'),
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: palette.textPrimary,
              ),
            ),
          ),
          Text(
            level.played == 0 ? '—' : '${level.played}',
            style: TextStyle(fontSize: 12.5, color: palette.textSecondary),
          ),
          const SizedBox(width: 14),
          SizedBox(
            width: 58,
            child: Text(
              best == null ? '—' : TimeFormat.clock(best),
              textAlign: TextAlign.end,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: palette.textPrimary,
                fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
