import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:sudoku/core/core.dart';

import '../../shared/theme/brand.dart';
import '../../shared/theme/sudoku_palette.dart';
import '../../shared/widgets/ambient_background.dart';
import '../../shared/widgets/brand_header.dart';
import '../../shared/widgets/pop_in.dart';
import '../../shared/widgets/press_scale.dart';
import '../game/domain/stats/journey.dart';
import '../game/presentation/controller/game_controller.dart';
import 'journey_art.dart';

class JourneyScreen extends StatefulWidget {
  const JourneyScreen({super.key});

  @override
  State<JourneyScreen> createState() => _JourneyScreenState();
}

class _JourneyScreenState extends State<JourneyScreen>
    with SingleTickerProviderStateMixin {
  final GameController _controller = DevCore.locator<GameController>();
  late final AnimationController _motion = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 16),
  )..repeat();
  late final ScrollController _scroll = ScrollController(
    initialScrollOffset: math.max(
      0,
      (_controller.journeyStars.where((s) => s > 0).length - 2) * tileHeight,
    ),
  );

  @override
  void dispose() {
    _motion.dispose();
    _scroll.dispose();
    super.dispose();
  }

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
      appBar: BrandAppBar(title: context.tr('sudoku.journey')),
      body: AmbientBackground(
        child: ListView.builder(
        controller: _scroll,
        reverse: true,
        itemExtent: tileHeight,
        itemCount: Journey.stages,
        itemBuilder: (context, stage) {
          final open = stage == 0 || stars[stage - 1] > 0;
          final current = open && stars[stage] == 0;
          final (_, land, deep) = zoneColors[stage ~/ Journey.zoneSize];
          final size = current ? 82.0 : 66.0;
          final done = stars[stage] > 0;
          final node = PressScale(
            onTap: open ? () => _play(stage) : null,
            child: Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: current ? Brand.sweep : null,
                color: current ? null : palette.surface,
                border: Border.all(
                  color: current
                      ? Colors.white
                      : open
                      ? land
                      : Brand.hairlineFor(palette.isDark),
                  width: current ? 4 : 3,
                ),
                boxShadow: current
                    ? Brand.depth()
                    : Brand.lift(open ? deep : Brand.ink),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  if (!open)
                    Icon(
                      Icons.lock_rounded,
                      size: size * 0.32,
                      color: palette.textSecondary.withValues(alpha: 0.55),
                    )
                  else
                    Text(
                      Journey.isChallenge(stage) ? '♛' : '${stage + 1}',
                      style: TextStyle(
                        fontSize: current ? 27 : 23,
                        fontWeight: FontWeight.w800,
                        color: current ? Colors.white : palette.textPrimary,
                        height: 1.1,
                      ),
                    ),
                  if (done)
                    Text(
                      '★' * stars[stage],
                      style: TextStyle(
                        fontSize: 12,
                        color: current ? Colors.white : Brand.yellow,
                        height: 1.3,
                      ),
                    ),
                ],
              ),
            ),
          );
          return RepaintBoundary(
            child: CustomPaint(
              painter: SegmentPainter(
                stage,
                open,
                _motion,
                isDark: palette.isDark,
              ),
              child: Stack(
                children: <Widget>[
                  Align(
                    alignment: Alignment(nodeX(stage.toDouble()) * 2 - 1, 0),
                    child: current
                        ? ScaleTransition(
                            scale: _motion.drive(
                              Animatable<double>.fromCallback(
                                (t) => 1 + 0.07 * math.sin(t * math.pi * 24),
                              ),
                            ),
                            child: node,
                          )
                        : PopIn(child: node),
                  ),
                  if (stage % Journey.zoneSize == 0)
                    Align(
                      alignment: Alignment.bottomCenter,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: palette.surface,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Brand.hairlineFor(palette.isDark),
                          ),
                          boxShadow: Brand.lift(),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: land,
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                            const SizedBox(width: 7),
                            Text(
                              context
                                  .tr(
                                    'sudoku.journey.zone${stage ~/ Journey.zoneSize}',
                                  )
                                  .toUpperCase(),
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1,
                                color: palette.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          );
          },
        ),
      ),
    );
  }
}
