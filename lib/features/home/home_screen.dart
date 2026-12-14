import 'dart:async';

import 'package:flutter/material.dart';
import 'package:sudoku/core/core.dart';

import '../../shared/theme/brand.dart';
import '../../shared/theme/sudoku_design.dart';
import '../../shared/widgets/ambient_background.dart';
import '../../shared/theme/sudoku_palette.dart';
import '../../shared/utils/time_format.dart';
import '../../shared/widgets/logo_mark.dart';
import '../../shared/widgets/press_scale.dart';
import '../game/domain/engine/sudoku_difficulty.dart';
import '../game/domain/settings/daily_challenge.dart';
import '../game/presentation/controller/game_controller.dart';
import 'modes_sheet.dart';
import '../journey/journey_art.dart';
import '../onboarding/first_run_intro.dart';
import '../onboarding/play_mode_ask.dart';
import '../../shared/settings/play_mode.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final GameController _controller = DevCore.locator<GameController>();
  SudokuDifficulty? _starting;
  bool _startingDaily = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(_firstRun());
      }
    });
  }

  /// First launch asks how the player wants to play, and only after that
  /// answer does it teach (or get out of the way). The question is asked once:
  /// a dismissed dialog counts as an answer, so the choice is never put to the
  /// player again - it lives in Settings from then on.
  Future<void> _firstRun() async {
    final store = PlayModeStore();
    if (!store.hasChosen) {
      final mode = await showPlayModeAsk(context);
      if (!mounted) {
        return;
      }
      // Dismissed: keep the default the store already reports, but record it,
      // so this is the one and only time the question is asked.
      await store.save(mode ?? store.mode);
    }
    if (!mounted) {
      return;
    }
    if (store.mode.showsIntro) {
      await FirstRunIntro.show(context);
    } else {
      await FirstRunIntro.markSeen();
    }
  }

  Future<void> _start(SudokuDifficulty difficulty) async {
    if (_controller.isGenerating) {
      return;
    }
    setState(() => _starting = difficulty);
    final started = await _controller.startNew(difficulty);
    if (!mounted) {
      return;
    }
    setState(() => _starting = null);
    if (started) {
      await context.pushRoute<void>('/game');
    }
  }

  Future<void> _startDaily() async {
    if (_controller.isGenerating) {
      return;
    }
    setState(() => _startingDaily = true);
    final started = await _controller.startDaily();
    if (!mounted) {
      return;
    }
    setState(() => _startingDaily = false);
    if (started) {
      await context.pushRoute<void>('/game');
    }
  }

  Future<void> _continue() async {
    _controller.resume();
    await context.pushRoute<void>('/game');
  }

  @override
  Widget build(BuildContext context) {
    final palette = SudokuPalette.of(context);
    return Scaffold(
      backgroundColor: palette.backgroundBottom,
      body: AmbientBackground(
        child: SafeArea(
          child: ListenableBuilder(
            listenable: _controller,
            builder: (context, _) {
              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                    children: <Widget>[
                      _TopBar(controller: _controller),
                      const SizedBox(height: 18),
                      const _Brand(),
                      const SizedBox(height: 26),
                      if (_controller.hasSavedGame) ...<Widget>[
                        _Reveal(
                          index: 0,
                          child: _ContinueCard(
                            controller: _controller,
                            onTap: _continue,
                          ),
                        ),
                        const SizedBox(height: 14),
                      ],
                      _Reveal(
                        index: 1,
                        child: _DailyCard(
                          controller: _controller,
                          loading: _startingDaily,
                          onTap: _startDaily,
                        ),
                      ),
                      const SizedBox(height: 22),
                      _Reveal(
                        index: 2,
                        child: Text(
                          context.tr('sudoku.home.newGame'),
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: palette.textSecondary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      for (var i = 0; i < SudokuDifficulty.values.length; i++)
                        _Reveal(
                          index: 3 + i,
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: _LevelTile(
                              difficulty: SudokuDifficulty.values[i],
                              loading: _starting == SudokuDifficulty.values[i],
                              onTap: () => _start(SudokuDifficulty.values[i]),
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
      ),
    );
  }
}

class _Reveal extends StatelessWidget {
  const _Reveal({required this.index, required this.child});

  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (reduced) {
      return child;
    }
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: Duration(milliseconds: 420 + index * 70),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, (1 - value) * 22),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.controller});

  final GameController controller;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.end,
      runSpacing: 10,
      children: <Widget>[
        _IconPill(
          icon: Icons.bolt_rounded,
          label: context.tr('sudoku.modes'),
          onTap: () => showModesSheet(context, controller),
        ),
        const SizedBox(width: 10),
        _IconPill(
          icon: Icons.person_rounded,
          label: context.tr('sudoku.profile'),
          onTap: () => context.pushRoute<void>('/profile'),
        ),
        const SizedBox(width: 10),
        _IconPill(
          icon: Icons.map_rounded,
          label: context.tr('sudoku.journey'),
          onTap: () => context.pushRoute<void>('/journey'),
        ),
        const SizedBox(width: 10),
        _IconPill(
          icon: Icons.bar_chart_rounded,
          label: context.tr('sudoku.stats'),
          onTap: () => context.pushRoute<void>('/stats'),
        ),
        const SizedBox(width: 10),
        _IconPill(
          icon: Icons.tune_rounded,
          label: context.tr('sudoku.settings'),
          onTap: () => context.pushRoute<void>('/settings'),
        ),
      ],
    );
  }
}

class _IconPill extends StatelessWidget {
  const _IconPill({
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

class _Brand extends StatelessWidget {
  const _Brand();

  @override
  Widget build(BuildContext context) {
    final palette = SudokuPalette.of(context);
    return Column(
      children: <Widget>[
        const LogoMark(size: 92),
        const SizedBox(height: 18),
        Text(
          context.tr('sudoku.title'),
          style: TextStyle(
            fontFamily: SudokuDesign.latinFont,
            fontSize: 38,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.2,
            color: palette.textPrimary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          context.tr('sudoku.tagline'),
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 14, color: palette.textSecondary),
        ),
      ],
    );
  }
}

class _ContinueCard extends StatelessWidget {
  const _ContinueCard({required this.controller, required this.onTap});

  final GameController controller;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = SudokuPalette.of(context);
    final state = controller.state!;
    return PressScale(
      onTap: onTap,
      scale: 0.98,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: Brand.sweep,
          borderRadius: BorderRadius.circular(BrandShape.rLg),
          boxShadow: Brand.depth(),
        ),
        child: Row(
          children: <Widget>[
            SizedBox(
              width: 58,
              height: 58,
              child: Stack(
                alignment: Alignment.center,
                children: <Widget>[
                  TweenAnimationBuilder<double>(
                    tween: Tween<double>(begin: 0, end: state.progress),
                    duration: const Duration(milliseconds: 900),
                    curve: Curves.easeOutCubic,
                    builder: (context, value, _) {
                      return CircularProgressIndicator(
                        value: value,
                        strokeWidth: 5,
                        backgroundColor: palette.onAccent.withValues(
                          alpha: 0.25,
                        ),
                        color: palette.onAccent,
                      );
                    },
                  ),
                  Icon(
                    Icons.play_arrow_rounded,
                    color: palette.onAccent,
                    size: 28,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    context.tr('sudoku.home.continue'),
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: palette.onAccent,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${context.tr('sudoku.level.${state.puzzle.difficulty.name}')}  ·  ${TimeFormat.clock(state.seconds)}  ·  ${(state.progress * 100).round()}%',
                    style: TextStyle(
                      fontSize: 13,
                      color: palette.onAccent.withValues(alpha: 0.85),
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Directionality.of(context) == TextDirection.rtl
                  ? Icons.chevron_left_rounded
                  : Icons.chevron_right_rounded,
              color: palette.onAccent,
            ),
          ],
        ),
      ),
    );
  }
}

class _DailyCard extends StatelessWidget {
  const _DailyCard({
    required this.controller,
    required this.loading,
    required this.onTap,
  });

  final GameController controller;
  final bool loading;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = SudokuPalette.of(context);
    final today = DateTime.now();
    final done = controller.isTodayDone;
    final level = DailyChallenge.difficultyFor(today);
    return PressScale(
      onTap: done || loading ? null : onTap,
      scale: 0.98,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: Brand.sweepDeep,
          borderRadius: BorderRadius.circular(BrandShape.rLg),
          boxShadow: Brand.depth(),
        ),
        child: Row(
          children: <Widget>[
            Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
              ),
              child: loading
                  ? const Padding(
                      padding: EdgeInsets.all(17),
                      child: CircularProgressIndicator(strokeWidth: 3),
                    )
                  : Icon(
                      done
                          ? Icons.check_circle_rounded
                          : Icons.calendar_today_rounded,
                      color: done ? palette.success : palette.saffron,
                      size: 28,
                    ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    context.tr('sudoku.home.daily'),
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    done
                        ? context.tr('sudoku.home.dailyDone')
                        : '${DailyChallenge.keyFor(today).substring(6)}/${DailyChallenge.keyFor(today).substring(4, 6)}  ·  ${context.tr('sudoku.level.${level.name}')}',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            if (controller.stats.currentStreak > 0)
              Row(
                children: <Widget>[
                  Icon(
                    Icons.local_fire_department_rounded,
                    color: Colors.white,
                    size: 22,
                  ),
                  const SizedBox(width: 2),
                  Text(
                    '${controller.stats.currentStreak}',
                    style: TextStyle(
                      fontFamily: SudokuDesign.latinFont,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _LevelTile extends StatelessWidget {
  const _LevelTile({
    required this.difficulty,
    required this.loading,
    required this.onTap,
  });

  final SudokuDifficulty difficulty;
  final bool loading;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = SudokuPalette.of(context);
    final controller = DevCore.locator<GameController>();
    final stats = controller.stats.of(difficulty);
    final best = stats.bestSeconds;
    return PressScale(
      onTap: onTap,
      scale: 0.98,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: BorderRadius.circular(BrandShape.rLg),
          border: Border.all(color: Brand.hairlineFor(palette.isDark)),
          boxShadow: Brand.lift(),
        ),
        child: Row(
          children: <Widget>[
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: <Color>[
                    zoneColors[difficulty.index].$2,
                    zoneColors[difficulty.index].$3,
                  ],
                ),
                borderRadius: BorderRadius.circular(BrandShape.rSm),
                boxShadow: Brand.lift(),
              ),
              child: CustomPaint(
                painter: SceneryPainter(
                  difficulty.index,
                  isDark: palette.isDark,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    context.tr('sudoku.level.${difficulty.name}'),
                    style: TextStyle(
                      fontSize: 16.5,
                      fontWeight: FontWeight.w700,
                      color: palette.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    best == null
                        ? context.tr('sudoku.level.${difficulty.name}.sub')
                        : context.tr(
                            'sudoku.home.best',
                            args: <String, Object?>{
                              'time': TimeFormat.clock(best),
                            },
                          ),
                    style: TextStyle(
                      fontSize: 12.5,
                      color: palette.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            if (loading)
              const SizedBox.square(
                dimension: 22,
                child: CircularProgressIndicator(strokeWidth: 2.6),
              )
            else
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  gradient: Brand.sweep,
                  shape: BoxShape.circle,
                  boxShadow: Brand.lift(Brand.indigo),
                ),
                child: const Icon(
                  Icons.play_arrow_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

