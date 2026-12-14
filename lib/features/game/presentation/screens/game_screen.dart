import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sudoku/core/core.dart';

import '../../../../shared/settings/play_mode.dart';
import '../../../../shared/theme/sudoku_palette.dart';
import '../../../../shared/widgets/ambient_background.dart';
import '../../../../shared/widgets/pill_button.dart';
import '../../domain/session/game_state.dart';
import '../controller/game_controller.dart';
import '../widgets/game_header.dart';
import '../widgets/hint_card.dart';
import '../widgets/number_pad.dart';
import '../widgets/result_overlay.dart';
import '../widgets/settings_sheet.dart';
import '../widgets/sudoku_board.dart';
import '../widgets/tool_bar.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  bool _coachDismissed = false;
  late final GameController _controller = DevCore.locator<GameController>();
  late final AppLifecycleListener _lifecycle;
  final FocusNode _focus = FocusNode(debugLabel: 'sudoku-game');
  bool _resultVisible = false;
  bool _resultScheduled = false;
  bool _redirecting = false;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onStateChange: (state) {
        if (state != AppLifecycleState.resumed) {
          _controller.pause();
        }
      },
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _controller.resume();
      }
    });
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _leave() {
    unawaited(_controller.leaveGame());
    if (context.canPopRoute) {
      context.popRoute();
    } else {
      context.goRoute('/');
    }
  }

  void _syncResult(GameState state) {
    if (!state.isFinished) {
      _resultVisible = false;
      _resultScheduled = false;
      return;
    }
    if (_resultVisible || _resultScheduled) {
      return;
    }
    _resultScheduled = true;
    final delay = state.status == GameStatus.won
        ? const Duration(milliseconds: 1300)
        : const Duration(milliseconds: 700);
    Future<void>.delayed(delay, () {
      if (mounted) {
        setState(() => _resultVisible = true);
      }
    });
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) {
      return KeyEventResult.ignored;
    }
    final key = event.logicalKey;
    final digit = _digitFor(key);
    if (digit != null) {
      _controller.input(digit);
      return KeyEventResult.handled;
    }
    final ctrl =
        HardwareKeyboard.instance.isControlPressed ||
        HardwareKeyboard.instance.isMetaPressed;
    if (ctrl && key == LogicalKeyboardKey.keyZ) {
      _controller.undo();
      return KeyEventResult.handled;
    }
    if (ctrl && key == LogicalKeyboardKey.keyY) {
      _controller.redo();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.backspace ||
        key == LogicalKeyboardKey.delete ||
        key == LogicalKeyboardKey.digit0 ||
        key == LogicalKeyboardKey.numpad0) {
      _controller.erase();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.keyN) {
      _controller.toggleNotes();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.keyH) {
      _controller.hint();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.space || key == LogicalKeyboardKey.escape) {
      _controller.togglePause();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowUp) {
      _controller.moveSelection(-1, 0);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowDown) {
      _controller.moveSelection(1, 0);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowLeft) {
      _controller.moveSelection(0, -1);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowRight) {
      _controller.moveSelection(0, 1);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  int? _digitFor(LogicalKeyboardKey key) {
    final digits = <LogicalKeyboardKey, int>{
      LogicalKeyboardKey.digit1: 1,
      LogicalKeyboardKey.digit2: 2,
      LogicalKeyboardKey.digit3: 3,
      LogicalKeyboardKey.digit4: 4,
      LogicalKeyboardKey.digit5: 5,
      LogicalKeyboardKey.digit6: 6,
      LogicalKeyboardKey.digit7: 7,
      LogicalKeyboardKey.digit8: 8,
      LogicalKeyboardKey.digit9: 9,
      LogicalKeyboardKey.numpad1: 1,
      LogicalKeyboardKey.numpad2: 2,
      LogicalKeyboardKey.numpad3: 3,
      LogicalKeyboardKey.numpad4: 4,
      LogicalKeyboardKey.numpad5: 5,
      LogicalKeyboardKey.numpad6: 6,
      LogicalKeyboardKey.numpad7: 7,
      LogicalKeyboardKey.numpad8: 8,
      LogicalKeyboardKey.numpad9: 9,
    };
    return digits[key];
  }

  @override
  Widget build(BuildContext context) {
    final palette = SudokuPalette.of(context);
    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) {
          unawaited(_controller.leaveGame());
        }
      },
      child: Scaffold(
        backgroundColor: palette.backgroundBottom,
        body: AmbientBackground(
          child: ListenableBuilder(
            listenable: _controller,
            builder: (context, _) {
              final state = _controller.state;
              if (state == null) {
                if (!_controller.isGenerating && !_redirecting) {
                  _redirecting = true;
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (mounted) {
                      context.goRoute('/');
                    }
                  });
                }
                return const Center(child: CircularProgressIndicator());
              }
              _redirecting = false;
              _syncResult(state);
              return Focus(
                focusNode: _focus,
                autofocus: true,
                onKeyEvent: _onKey,
                child: Stack(
                  children: <Widget>[
                    SafeArea(child: _buildContent(context, state, palette)),
                    if (_resultVisible && _controller.result != null)
                      Positioned.fill(
                        child: ResultOverlay(
                          result: _controller.result!,
                          onAgain: _playAgain,
                          onHome: _goHome,
                          points: _controller.points,
                          onRevive: _controller.canRevive
                              ? () {
                                  if (_controller.revive()) {
                                    setState(() => _resultVisible = false);
                                  }
                                }
                              : null,
                        ),
                      ),
                    if (_controller.isGenerating)
                      Positioned.fill(
                        child: ColoredBox(
                          color: palette.backgroundBottom.withValues(
                            alpha: 0.7,
                          ),
                          child: const Center(
                            child: CircularProgressIndicator(),
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Future<void> _openSettings() async {
    final wasPlaying = _controller.state?.isPlaying ?? false;
    _controller.pause();
    await showSettingsSheet(context, _controller);
    if (mounted && wasPlaying) {
      _controller.resume();
    }
  }

  Future<void> _playAgain() async {
    setState(() {
      _resultVisible = false;
      _resultScheduled = false;
    });
    await _controller.replay();
  }

  Future<void> _goHome() async {
    await _controller.leaveGame();
    if (!mounted) {
      return;
    }
    context.goRoute('/');
  }

  Widget _buildContent(
    BuildContext context,
    GameState state,
    SudokuPalette palette,
  ) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Landscape and tablet: the board sits on the left at the size the
        // height allows and the controls take a fixed column on the right.
        final wide =
            constraints.maxWidth >= 700 &&
            constraints.maxWidth > constraints.maxHeight;
        final header = GameHeader(
          controller: _controller,
          state: state,
          onBack: _leave,
          onSettings: _openSettings,
        );
        final hint = AnimatedSize(
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: state.activeHint == null
              ? const SizedBox(width: double.infinity)
              : Padding(
                  padding: const EdgeInsets.only(top: 14),
                  child: HintCard(
                    hint: state.activeHint!,
                    onApply: _controller.hint,
                    onDismiss: _controller.dismissHint,
                  ),
                ),
        );
        final tools = GameToolBar(
          state: state,
          onUndo: _controller.undo,
          onRedo: _controller.redo,
          onErase: _controller.erase,
          onNotes: _controller.toggleNotes,
          onAutoNotes: _controller.fillNotes,
          onHint: _controller.hint,
        );
        final pad = NumberPad(state: state, onDigit: _controller.input);
        if (wide) {
          final sideWidth = (constraints.maxWidth * 0.36).clamp(320.0, 460.0);
          final boardSize = <double>[
            constraints.maxHeight - 48,
            constraints.maxWidth - sideWidth - 88,
            720,
          ].reduce(math.min).clamp(240.0, 720.0);
          return Padding(
            padding: const EdgeInsets.all(24),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Center(child: _boardStack(state, boardSize, palette)),
                ),
                const SizedBox(width: 32),
                SizedBox(
                  width: sideWidth,
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        header,
                        _coach(state, palette),
                        hint,
                        const SizedBox(height: 28),
                        tools,
                        const SizedBox(height: 22),
                        pad,
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        }
        // Portrait: the board is square, so it is limited by the width, by the
        // height left over after the chrome, and by a cap that keeps a tablet
        // from turning into a wall of grid.
        const reserved = 60.0 + 92.0 + 72.0 + 64.0;
        final available = constraints.maxHeight - reserved;
        // The column is capped and padded, so the board is measured against
        // the column, not the window: a tablet must not draw a grid wider
        // than the space it was given.
        final column = math.min(constraints.maxWidth, 560.0);
        final boardSize = <double>[
          column - 32,
          available < 240 ? 240 : available,
        ].reduce(math.min).clamp(200.0, 528.0);
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
              child: Column(
                children: <Widget>[
                  header,
                  const SizedBox(height: 18),
                  _coach(state, palette),
                  _boardStack(state, boardSize, palette),
                  hint,
                  const SizedBox(height: 18),
                  tools,
                  const SizedBox(height: 16),
                  pad,
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  /// Guided play offers the hint button until the player has placed a digit;
  /// free play never does.
  Widget _coach(GameState state, SudokuPalette palette) {
    if (_coachDismissed || !PlayModeStore().mode.teaches) {
      return const SizedBox.shrink();
    }
    for (var cell = 0; cell < 81; cell++) {
      if (state.values[cell] != 0 && !state.isGiven(cell)) {
        return const SizedBox.shrink();
      }
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
        decoration: BoxDecoration(
          color: palette.accent.withValues(alpha: palette.isDark ? 0.16 : 0.08),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: palette.accent.withValues(alpha: 0.35)),
        ),
        child: Row(
          children: <Widget>[
            Icon(Icons.lightbulb_rounded, size: 18, color: palette.accent),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                context.tr('sudoku.coach.tip'),
                style: TextStyle(
                  fontSize: 12.5,
                  height: 1.35,
                  color: palette.textPrimary,
                ),
              ),
            ),
            IconButton(
              onPressed: () => setState(() => _coachDismissed = true),
              icon: Icon(Icons.close_rounded, size: 18, color: palette.textSecondary),
              visualDensity: VisualDensity.compact,
            ),
          ],
        ),
      ),
    );
  }

  Widget _boardStack(GameState state, double size, SudokuPalette palette) {
    return SizedBox.square(
      dimension: size,
      child: Stack(
        children: <Widget>[
          SudokuBoard(controller: _controller, size: size),
          Positioned.fill(
            child: IgnorePointer(
              ignoring: state.status != GameStatus.paused,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 260),
                child: state.status == GameStatus.paused
                    ? _PauseCover(
                        key: const ValueKey<String>('paused'),
                        palette: palette,
                        onResume: _controller.resume,
                      )
                    : const SizedBox.shrink(key: ValueKey<String>('playing')),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PauseCover extends StatelessWidget {
  const _PauseCover({super.key, required this.palette, required this.onResume});

  final SudokuPalette palette;
  final VoidCallback onResume;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: palette.gridLine, width: 1.5),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              Icons.pause_circle_filled_rounded,
              size: 64,
              color: palette.accent,
            ),
            const SizedBox(height: 14),
            Text(
              context.tr('sudoku.paused'),
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: palette.textPrimary,
              ),
            ),
            const SizedBox(height: 18),
            PillButton(
              label: context.tr('sudoku.resume'),
              icon: Icons.play_arrow_rounded,
              onTap: onResume,
            ),
          ],
        ),
      ),
    );
  }
}
