import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:sudoku/core/core.dart';

import '../../shared/theme/sudoku_palette.dart';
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
      body: ListView.builder(
        controller: _scroll,
        reverse: true,
        itemExtent: tileHeight,
        itemCount: Journey.stages,
        itemBuilder: (context, stage) {
          final open = stage == 0 || stars[stage - 1] > 0;
          final current = open && stars[stage] == 0;
          final (_, land, deep) = zoneColors[stage ~/ Journey.zoneSize];
          final size = current ? 84.0 : 68.0;
          final node = PressScale(
            onTap: open ? () => _play(stage) : null,
            child: Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: open ? land : const Color(0xFF9A98A0),
                border: Border.all(color: Colors.white, width: 5),
                boxShadow: <BoxShadow>[
                  BoxShadow(color: deep, offset: const Offset(0, 6)),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  if (!open)
                    const Icon(Icons.lock_rounded, color: Colors.white)
                  else
                    Text(
                      Journey.isChallenge(stage) ? '♛' : '${stage + 1}',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  if (stars[stage] > 0)
                    Text(
                      '★' * stars[stage],
                      style: TextStyle(fontSize: 13, color: palette.saffron),
                    ),
                ],
              ),
            ),
          );
          return RepaintBoundary(
            child: CustomPaint(
              painter: SegmentPainter(stage, open, _motion),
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
                      child: Chip(
                        label: Text(
                          context.tr(
                            'sudoku.journey.zone${stage ~/ Journey.zoneSize}',
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
