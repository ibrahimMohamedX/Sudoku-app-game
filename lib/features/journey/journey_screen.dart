import 'package:flutter/material.dart';
import 'package:sudoku/core/core.dart';

import '../../shared/theme/sudoku_palette.dart';
import '../../shared/widgets/ambient_background.dart';
import '../../shared/widgets/pop_in.dart';
import '../../shared/widgets/press_scale.dart';
import '../game/domain/stats/journey.dart';
import '../game/presentation/controller/game_controller.dart';

class JourneyScreen extends StatefulWidget {
  const JourneyScreen({super.key});

  @override
  State<JourneyScreen> createState() => _JourneyScreenState();
}

class _JourneyScreenState extends State<JourneyScreen> {
  final GameController _controller = DevCore.locator<GameController>();

  Future<void> _play(int stage) async {
    if (_controller.isGenerating) {
      return;
    }
    final started = await _controller.startJourney(stage);
    if (!started || !mounted) {
      return;
    }
    await context.pushRoute<void>('/game');
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = SudokuPalette.of(context);
    final stars = _controller.journeyStars;
    return Scaffold(
      backgroundColor: palette.backgroundBottom,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Text(context.tr('sudoku.journey')),
      ),
      body: AmbientBackground(
        child: ListView.builder(
          padding: const EdgeInsets.all(24),
          itemCount: Journey.stages,
          itemBuilder: (context, stage) {
            final open = stage == 0 || stars[stage - 1] > 0;
            final challenge = Journey.isChallenge(stage);
            final color = <Color>[
              palette.success,
              palette.accent,
              palette.saffron,
              palette.error,
            ][stage ~/ Journey.zoneSize];
            final current = open && stars[stage] == 0;
            return Column(
              children: <Widget>[
                if (stage % Journey.zoneSize == 0)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Text(
                      context.tr(
                        'sudoku.journey.zone${stage ~/ Journey.zoneSize}',
                      ),
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: palette.textPrimary,
                      ),
                    ),
                  ),
                Align(
                  alignment: Alignment(const [-0.6, 0.0, 0.6, 0.0][stage % 4], 0),
                  child: Opacity(
                    opacity: open ? 1 : 0.35,
                    child: PopIn(
                      child: PressScale(
                      onTap: open ? () => _play(stage) : null,
                      child: Container(
                        width: current ? 92 : 76,
                        height: current ? 92 : 76,
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: <Color>[
                              palette.surface,
                              color.withValues(alpha: 0.3),
                            ],
                          ),
                          border: Border.all(
                            color: color,
                            width: challenge ? 4 : 2,
                          ),
                          boxShadow: <BoxShadow>[
                            if (current)
                              BoxShadow(
                                color: color.withValues(alpha: 0.45),
                                blurRadius: 24,
                              ),
                          ],
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            if (open)
                              Text(
                                '${stage + 1}',
                                style: TextStyle(fontSize: 22, color: color),
                              )
                            else
                              Icon(Icons.lock_rounded, color: color),
                            Text(
                              '★' * stars[stage] + '☆' * (3 - stars[stage]),
                              style: TextStyle(fontSize: 12, color: color),
                            ),
                          ],
                        ),
                      ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
