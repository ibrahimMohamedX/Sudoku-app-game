import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:sudoku/core/core.dart';

import '../../shared/theme/sudoku_palette.dart';
import '../game/domain/stats/progress.dart';
import '../game/presentation/controller/game_controller.dart';

class ProgressPanel extends StatelessWidget {
  const ProgressPanel({super.key, required this.controller, this.profile = false});

  final bool profile;

  final GameController controller;

  @override
  Widget build(BuildContext context) {
    final palette = SudokuPalette.of(context);
    final xp = Progress.xp(controller.stats);
    final history = controller.history;
    final recent = history.skip(math.max(0, history.length - 14)).toList();
    final slowest = recent.fold(1, (m, r) => math.max(m, r.seconds));
    final text = TextStyle(color: palette.textPrimary);
    return Container(
      padding: const EdgeInsets.all(18),
      margin: const EdgeInsets.only(bottom: 18),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (profile) ...<Widget>[
          Text(
            context.tr(
              'sudoku.progress.level',
              args: <String, Object?>{
                'n': 1 + xp ~/ Progress.xpPerLevel,
                'points': controller.points,
              },
            ),
            style: text.copyWith(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          TweenAnimationBuilder<double>(
            tween: Tween<double>(
              begin: 0,
              end: (xp % Progress.xpPerLevel) / Progress.xpPerLevel,
            ),
            duration: const Duration(milliseconds: 700),
            builder: (context, value, _) =>
                LinearProgressIndicator(value: value, minHeight: 8),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              for (final id in Progress.achievements(
                controller.stats,
                history,
                controller.journeyStars,
              ).keys)
                Chip(
                  backgroundColor: controller.unlocked.contains(id)
                      ? palette.saffron.withValues(alpha: 0.3)
                      : null,
                  avatar: Icon(
                    controller.unlocked.contains(id)
                        ? Icons.emoji_events_rounded
                        : Icons.lock_rounded,
                    size: 18,
                  ),
                  label: Text(context.tr('sudoku.badge.$id')),
                ),
            ],
          ),
          ] else ...<Widget>[
          const SizedBox(height: 12),
          Text(
            context.tr(
              'sudoku.progress.totals',
              args: <String, Object?>{
                'mistakes': history.fold<int>(0, (t, r) => t + r.mistakes),
                'hints': history.fold<int>(0, (t, r) => t + r.hints),
              },
            ),
            style: text,
          ),
          if (recent.isNotEmpty) ...<Widget>[
            const SizedBox(height: 16),
            Text(context.tr('sudoku.progress.recent'), style: text),
            const SizedBox(height: 8),
            SizedBox(
              height: 80,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  for (final record in recent)
                    Flexible(
                      child: Container(
                        width: 18,
                        height: 10 + 70 * record.seconds / slowest,
                        margin: const EdgeInsets.symmetric(horizontal: 2),
                        decoration: BoxDecoration(
                          color: record.won
                              ? palette.success
                              : palette.error,
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
          ],
        ],
      ),
    );
  }
}
