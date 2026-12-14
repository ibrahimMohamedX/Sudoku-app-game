import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../shared/theme/brand.dart';
import '../../../../shared/theme/sudoku_design.dart';
import '../../../../shared/theme/sudoku_palette.dart';
import '../../domain/engine/sudoku_geometry.dart';
import '../../domain/session/game_event.dart';
import '../../domain/session/game_state.dart';
import '../../domain/session/hint_info.dart';
import '../controller/game_controller.dart';

class SudokuBoard extends StatefulWidget {
  const SudokuBoard({super.key, required this.controller, required this.size});

  final GameController controller;
  final double size;

  @override
  State<SudokuBoard> createState() => _SudokuBoardState();
}

class _SudokuBoardState extends State<SudokuBoard>
    with TickerProviderStateMixin {
  late final AnimationController _wave;
  late final AnimationController _shake;
  late final AnimationController _boardShake;
  late final AnimationController _pulse;
  StreamSubscription<GameEvent>? _subscription;
  int _waveCenter = 40;
  List<int> _waveCells = const <int>[];
  int _shakeCell = -1;
  int _popCell = -1;
  int _popToken = 0;
  bool _pulsing = false;

  @override
  void initState() {
    super.initState();
    _wave = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    _shake = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
    _boardShake = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    );
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1300),
    );
    _subscription = widget.controller.events.listen(_onEvent);
  }

  @override
  void dispose() {
    unawaited(_subscription?.cancel());
    _wave.dispose();
    _shake.dispose();
    _boardShake.dispose();
    _pulse.dispose();
    super.dispose();
  }

  bool get _reduced => MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  void _onEvent(GameEvent event) {
    if (!mounted) {
      return;
    }
    switch (event.type) {
      case GameEventType.place:
      case GameEventType.hintReveal:
        setState(() {
          _popCell = event.cell;
          _popToken++;
        });
      case GameEventType.mistake:
        _shakeCell = event.cell;
        if (!_reduced) {
          _shake.forward(from: 0);
        }
      case GameEventType.unitComplete:
        _waveCenter = event.cell;
        _waveCells = <int>{
          for (final unit in event.units) ...SudokuGeometry.units[unit],
        }.toList();
        if (!_reduced) {
          _wave.duration = const Duration(milliseconds: 900);
          _wave.forward(from: 0);
        }
      case GameEventType.won:
        _waveCenter = 40;
        _waveCells = List<int>.generate(81, (i) => i);
        if (!_reduced) {
          _wave.duration = const Duration(milliseconds: 1500);
          _wave.forward(from: 0);
        }
      case GameEventType.lost:
        if (!_reduced) {
          _boardShake.forward(from: 0);
        }
      default:
        break;
    }
  }

  void _syncPulse(bool wanted) {
    if (wanted == _pulsing) {
      return;
    }
    _pulsing = wanted;
    if (wanted && !_reduced) {
      _pulse.repeat(reverse: true);
    } else {
      _pulse.stop();
      _pulse.value = 0;
    }
  }

  int _cellAt(Offset local) {
    final cellSize = widget.size / 9;
    final col = (local.dx / cellSize).floor().clamp(0, 8);
    final row = (local.dy / cellSize).floor().clamp(0, 8);
    return row * 9 + col;
  }

  void _select(Offset local) {
    final cell = _cellAt(local);
    if (cell != widget.controller.state?.selected) {
      widget.controller.select(cell);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = SudokuPalette.of(context);
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final state = widget.controller.state;
        if (state == null) {
          return SizedBox.square(dimension: widget.size);
        }
        final highlight = widget.controller.settings.highlightRelated;
        _syncPulse(state.activeHint != null);
        final board = _buildBoard(context, state, palette, highlight);
        return AnimatedBuilder(
          animation: _boardShake,
          builder: (context, child) {
            final t = _boardShake.value;
            final dx = math.sin(t * math.pi * 7) * (1 - t) * 9;
            return Transform.translate(offset: Offset(dx, 0), child: child);
          },
          child: board,
        );
      },
    );
  }

  Widget _buildBoard(
    BuildContext context,
    GameState state,
    SudokuPalette palette,
    bool highlight,
  ) {
    final size = widget.size;
    final cellSize = size / 9;
    final selected = state.selected;
    final selectedValue = selected >= 0 ? state.values[selected] : 0;
    final radius = BorderRadius.circular(size * 0.045);
    final cells = <Widget>[];
    for (var cell = 0; cell < 81; cell++) {
      final row = SudokuGeometry.row(cell);
      final col = SudokuGeometry.col(cell);
      final value = state.values[cell];
      final wrong =
          state.isWrong(cell) || (value != 0 && state.hasConflict(cell));
      Widget view = _CellView(
        size: cellSize,
        value: value,
        notes: state.notes[cell],
        given: state.isGiven(cell),
        wrong: wrong,
        bg: _backgroundFor(
          palette: palette,
          state: state,
          cell: cell,
          selected: selected,
          selectedValue: selectedValue,
          wrong: wrong,
          highlight: highlight,
        ),
        palette: palette,
        noteHighlight: highlight ? selectedValue : 0,
        pop: cell == _popCell && !state.isGiven(cell),
        popToken: _popToken,
        label: _semanticsLabel(row, col, value),
      );
      if (cell == _shakeCell) {
        view = AnimatedBuilder(
          animation: _shake,
          builder: (context, child) {
            final t = _shake.value;
            final dx = math.sin(t * math.pi * 6) * (1 - t) * cellSize * 0.14;
            return Transform.translate(offset: Offset(dx, 0), child: child);
          },
          child: view,
        );
      }
      cells.add(
        Positioned(
          left: col * cellSize,
          top: row * cellSize,
          width: cellSize,
          height: cellSize,
          child: view,
        ),
      );
    }
    final selectionVisible = selected >= 0 && state.isPlaying;
    final selRow = selectionVisible ? SudokuGeometry.row(selected) : 4;
    final selCol = selectionVisible ? SudokuGeometry.col(selected) : 4;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (details) => _select(details.localPosition),
      onPanStart: (details) => _select(details.localPosition),
      onPanUpdate: (details) => _select(details.localPosition),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: Brand.depth(Brand.indigo),
        ),
        child: ClipRRect(
          borderRadius: radius,
          child: SizedBox.square(
            dimension: size,
            child: RepaintBoundary(
              child: Stack(
                children: <Widget>[
                  ColoredBox(
                    color: palette.cellBase,
                    child: SizedBox.square(dimension: size),
                  ),
                  ...cells,
                  IgnorePointer(
                    child: CustomPaint(
                      size: Size.square(size),
                      painter: _WavePainter(
                        progress: _wave,
                        center: _waveCenter,
                        cells: _waveCells,
                        color: palette.accent,
                      ),
                    ),
                  ),
                  IgnorePointer(
                    child: CustomPaint(
                      size: Size.square(size),
                      painter: _HintPainter(
                        pulse: _pulse,
                        hint: state.activeHint,
                        accent: palette.accent,
                        glow: palette.accent,
                      ),
                    ),
                  ),
                  IgnorePointer(
                    child: CustomPaint(
                      size: Size.square(size),
                      painter: _GridPainter(
                        line: palette.gridLine,
                        strong: palette.gridStrong,
                      ),
                    ),
                  ),
                  // The ring jumps to the tapped cell. Sliding it there drew
                  // its border across every cell between the two, which read
                  // as unrelated cells lighting up on the way.
                  Positioned(
                    left: selCol * cellSize,
                    top: selRow * cellSize,
                    width: cellSize,
                    height: cellSize,
                    child: IgnorePointer(
                      child: AnimatedOpacity(
                        duration: const Duration(milliseconds: 140),
                        opacity: selectionVisible ? 1 : 0,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(
                              cellSize * 0.16,
                            ),
                            border: Border.all(
                              color: palette.selectedBorder,
                              width: 2.6,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Color _backgroundFor({
    required SudokuPalette palette,
    required GameState state,
    required int cell,
    required int selected,
    required int selectedValue,
    required bool wrong,
    required bool highlight,
  }) {
    // Every cell is the same paper. Blocks are drawn with lines, never tints.
    final base = palette.cellBase;
    if (wrong) {
      return palette.errorBg;
    }
    if (selected < 0 || !state.isPlaying) {
      return base;
    }
    if (cell == selected) {
      return palette.selected;
    }
    if (highlight &&
        selectedValue != 0 &&
        state.values[cell] == selectedValue) {
      return palette.sameDigit;
    }
    if (highlight && SudokuGeometry.arePeers(cell, selected)) {
      return palette.related;
    }
    return base;
  }

  String _semanticsLabel(int row, int col, int value) {
    final place = 'R${row + 1} C${col + 1}';
    return value == 0 ? '$place empty' : '$place $value';
  }
}

class _CellView extends StatelessWidget {
  const _CellView({
    required this.size,
    required this.value,
    required this.notes,
    required this.given,
    required this.wrong,
    required this.bg,
    required this.palette,
    required this.noteHighlight,
    required this.pop,
    required this.popToken,
    required this.label,
  });

  final double size;
  final int value;
  final int notes;
  final bool given;
  final bool wrong;
  final Color bg;
  final SudokuPalette palette;
  final int noteHighlight;
  final bool pop;
  final int popToken;
  final String label;

  @override
  Widget build(BuildContext context) {
    Widget content = const SizedBox.shrink();
    if (value != 0) {
      final color = wrong
          ? palette.error
          : given
          ? palette.given
          : palette.entered;
      final text = Text(
        '$value',
        style: TextStyle(
          fontFamily: SudokuDesign.latinFont,
          // Same face, same size, same weight for givens and entries: the
          // only thing that separates them is colour. A player's digit is
          // the same object as a printed one, just in the accent hue.
          fontSize: size * 0.58,
          fontWeight: FontWeight.w700,
          color: color,
          height: 1,
        ),
      );
      content = pop
          ? TweenAnimationBuilder<double>(
              key: ValueKey<int>(popToken),
              tween: Tween<double>(begin: 0.5, end: 1),
              duration: const Duration(milliseconds: 340),
              curve: Curves.easeOutBack,
              builder: (context, scale, child) {
                return Transform.scale(scale: scale, child: child);
              },
              child: text,
            )
          : text;
    } else if (notes != 0) {
      content = CustomPaint(
        size: Size.square(size * 0.96),
        painter: _NotesPainter(
          mask: notes,
          color: palette.note,
          highlightColor: palette.accent,
          highlightDigit: noteHighlight,
        ),
      );
    }
    return Semantics(
      label: label,
      excludeSemantics: true,
      child: Container(
        // The fill is set, not animated: a tap must paint the new selection's
        // peers on the next frame, never cross-fade the old selection out.
        color: bg,
        alignment: Alignment.center,
        child: content,
      ),
    );
  }
}

class _NotesPainter extends CustomPainter {
  const _NotesPainter({
    required this.mask,
    required this.color,
    required this.highlightColor,
    required this.highlightDigit,
  });

  final int mask;
  final Color color;
  final Color highlightColor;
  final int highlightDigit;

  @override
  void paint(Canvas canvas, Size size) {
    final slot = size.width / 3;
    // The nine note positions, drawn faintly, so a note reads as a 3x3 grid
    // inside the cell instead of loose marks floating in it.
    final grid = Paint()
      ..color = color.withValues(alpha: 0.16)
      ..strokeWidth = 1;
    for (var i = 1; i < 3; i++) {
      canvas.drawLine(
        Offset(slot * i, size.height * 0.04),
        Offset(slot * i, size.height * 0.96),
        grid,
      );
      canvas.drawLine(
        Offset(size.width * 0.04, slot * i),
        Offset(size.width * 0.96, slot * i),
        grid,
      );
    }
    for (var digit = 1; digit <= 9; digit++) {
      if (mask & (1 << (digit - 1)) == 0) {
        continue;
      }
      final emphasized = digit == highlightDigit;
      final painter = TextPainter(
        text: TextSpan(
          text: '$digit',
          style: TextStyle(
            fontFamily: SudokuDesign.latinFont,
            fontSize: size.width * 0.31,
            fontWeight: emphasized ? FontWeight.w700 : FontWeight.w600,
            color: emphasized ? highlightColor : color,
            height: 1,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final row = (digit - 1) ~/ 3;
      final col = (digit - 1) % 3;
      painter.paint(
        canvas,
        Offset(
          col * slot + (slot - painter.width) / 2,
          row * slot + (slot - painter.height) / 2,
        ),
      );
      painter.dispose();
    }
  }

  @override
  bool shouldRepaint(_NotesPainter old) {
    return old.mask != mask ||
        old.color != color ||
        old.highlightColor != highlightColor ||
        old.highlightDigit != highlightDigit;
  }
}

class _GridPainter extends CustomPainter {
  const _GridPainter({required this.line, required this.strong});

  final Color line;
  final Color strong;

  @override
  void paint(Canvas canvas, Size size) {
    final cell = size.width / 9;
    final thin = Paint()
      ..color = line
      ..strokeWidth = 1;
    final thick = Paint()
      ..color = strong.withValues(alpha: 0.55)
      ..strokeWidth = 2.2;
    for (var i = 1; i < 9; i++) {
      if (i % 3 == 0) {
        continue;
      }
      final offset = i * cell;
      canvas.drawLine(Offset(offset, 0), Offset(offset, size.height), thin);
      canvas.drawLine(Offset(0, offset), Offset(size.width, offset), thin);
    }
    for (var i = 1; i < 3; i++) {
      final offset = i * cell * 3;
      canvas.drawLine(Offset(offset, 0), Offset(offset, size.height), thick);
      canvas.drawLine(Offset(0, offset), Offset(size.width, offset), thick);
    }
    final border = Paint()
      ..color = strong.withValues(alpha: 0.75)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Offset.zero & size,
        Radius.circular(size.width * 0.03),
      ).deflate(1.6),
      border,
    );
  }

  @override
  bool shouldRepaint(_GridPainter old) {
    return old.line != line || old.strong != strong;
  }
}

class _WavePainter extends CustomPainter {
  _WavePainter({
    required this.progress,
    required this.center,
    required this.cells,
    required this.color,
  }) : super(repaint: progress);

  final Animation<double> progress;
  final int center;
  final List<int> cells;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress.value;
    if (t <= 0 || t >= 1 || cells.isEmpty) {
      return;
    }
    final cell = size.width / 9;
    final centerRow = SudokuGeometry.row(center);
    final centerCol = SudokuGeometry.col(center);
    final reach = t * 14;
    for (final index in cells) {
      final dr = (SudokuGeometry.row(index) - centerRow).toDouble();
      final dc = (SudokuGeometry.col(index) - centerCol).toDouble();
      final distance = math.sqrt(dr * dr + dc * dc) * 1.3;
      final local = reach - distance;
      if (local <= 0 || local >= 3) {
        continue;
      }
      final pulse = math.sin(local / 3 * math.pi);
      final rect = Rect.fromLTWH(
        SudokuGeometry.col(index) * cell,
        SudokuGeometry.row(index) * cell,
        cell,
        cell,
      ).inflate(pulse * 1.5);
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, Radius.circular(cell * 0.18)),
        Paint()..color = color.withValues(alpha: 0.62 * pulse),
      );
    }
  }

  @override
  bool shouldRepaint(_WavePainter old) {
    return old.center != center || old.cells != cells || old.color != color;
  }
}

class _HintPainter extends CustomPainter {
  _HintPainter({
    required this.pulse,
    required this.hint,
    required this.accent,
    required this.glow,
  }) : super(repaint: pulse);

  final Animation<double> pulse;
  final HintInfo? hint;
  final Color accent;
  final Color glow;

  @override
  void paint(Canvas canvas, Size size) {
    final info = hint;
    if (info == null) {
      return;
    }
    final cell = size.width / 9;
    final beat = Curves.easeInOut.transform(pulse.value);
    if (info.unitIndex >= 0) {
      final tint = Paint()..color = accent.withValues(alpha: 0.10);
      for (final index in SudokuGeometry.units[info.unitIndex]) {
        canvas.drawRect(_rectOf(index, cell), tint);
      }
    }
    for (final index in info.focusCells) {
      final rect = _rectOf(index, cell).deflate(2);
      final rrect = RRect.fromRectAndRadius(rect, Radius.circular(cell * 0.2));
      canvas.drawRRect(
        rrect,
        Paint()..color = glow.withValues(alpha: 0.16 + 0.18 * beat),
      );
      canvas.drawRRect(
        rrect,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4
          ..color = glow.withValues(alpha: 0.55 + 0.45 * beat),
      );
    }
    final target = RRect.fromRectAndRadius(
      _rectOf(info.cell, cell).deflate(1).inflate(beat * 2.5),
      Radius.circular(cell * 0.22),
    );
    canvas.drawRRect(
      target,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = glow,
    );
  }

  Rect _rectOf(int index, double cell) {
    return Rect.fromLTWH(
      SudokuGeometry.col(index) * cell,
      SudokuGeometry.row(index) * cell,
      cell,
      cell,
    );
  }

  @override
  bool shouldRepaint(_HintPainter old) {
    return old.hint != hint || old.accent != accent || old.glow != glow;
  }
}
