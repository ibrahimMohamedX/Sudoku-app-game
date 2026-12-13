import '../engine/logic_solver.dart';
import '../engine/sudoku_difficulty.dart';
import '../engine/sudoku_geometry.dart';
import '../engine/sudoku_puzzle.dart';
import 'game_event.dart';
import 'game_state.dart';
import 'hint_info.dart';

class GameSession {
  GameSession(this._state);

  factory GameSession.start(SudokuPuzzle puzzle, {int maxMistakes = 3}) {
    return GameSession(GameState.fresh(puzzle, maxMistakes: maxMistakes));
  }

  static const int historyLimit = 200;

  GameState _state;

  GameState get state => _state;

  List<GameEvent> select(int cell) {
    if (_state.isFinished || cell < -1 || cell > 80) {
      return const <GameEvent>[];
    }
    _state = _state.copyWith(selected: cell, clearHint: true);
    return <GameEvent>[GameEvent(GameEventType.select, cell: cell)];
  }

  List<GameEvent> moveSelection(int rowDelta, int colDelta) {
    final current = _state.selected;
    if (current < 0) {
      return select(40);
    }
    final row = (SudokuGeometry.row(current) + rowDelta).clamp(0, 8);
    final col = (SudokuGeometry.col(current) + colDelta).clamp(0, 8);
    return select(row * 9 + col);
  }

  List<GameEvent> toggleNotesMode() {
    if (_state.isFinished) {
      return const <GameEvent>[];
    }
    _state = _state.copyWith(notesMode: !_state.notesMode);
    return const <GameEvent>[];
  }

  void timeUp() {
    if (_state.isPlaying) {
      _state = _state.copyWith(status: GameStatus.lost);
    }
  }

  bool revive() {
    if (_state.status != GameStatus.lost || _state.revived) {
      return false;
    }
    _state = _state.copyWith(
      status: GameStatus.playing,
      mistakes: _state.maxMistakes - 1,
      revived: true,
    );
    return true;
  }

  List<GameEvent> input(int digit) {
    final cell = _state.selected;
    if (!_state.isPlaying || cell < 0 || digit < 1 || digit > 9) {
      return const <GameEvent>[];
    }
    if (_state.isLocked(cell)) {
      return const <GameEvent>[];
    }
    if (_state.notesMode) {
      return _toggleNote(cell, digit);
    }
    return _place(cell, digit);
  }

  List<GameEvent> erase() {
    final cell = _state.selected;
    if (!_state.isPlaying || cell < 0 || _state.isLocked(cell)) {
      return const <GameEvent>[];
    }
    if (_state.values[cell] == 0 && _state.notes[cell] == 0) {
      return const <GameEvent>[];
    }
    final snapshot = _snapshot();
    final values = List<int>.of(_state.values)..[cell] = 0;
    final notes = List<int>.of(_state.notes)..[cell] = 0;
    _commit(snapshot, values: values, notes: notes);
    return <GameEvent>[GameEvent(GameEventType.erase, cell: cell)];
  }

  List<GameEvent> undo() {
    if (!_state.canUndo) {
      return const <GameEvent>[];
    }
    final stack = List<BoardSnapshot>.of(_state.undoStack);
    while (stack.isNotEmpty) {
      final merged = _state.merge(stack.removeLast());
      if (_differs(merged)) {
        _state = _state.copyWith(
          values: List<int>.unmodifiable(merged.values),
          notes: List<int>.unmodifiable(merged.notes),
          undoStack: stack,
          redoStack: <BoardSnapshot>[..._state.redoStack, _snapshot()],
          clearHint: true,
        );
        return const <GameEvent>[GameEvent(GameEventType.undo)];
      }
    }
    return const <GameEvent>[];
  }

  List<GameEvent> redo() {
    if (!_state.canRedo) {
      return const <GameEvent>[];
    }
    final stack = List<BoardSnapshot>.of(_state.redoStack);
    while (stack.isNotEmpty) {
      final merged = _state.merge(stack.removeLast());
      if (_differs(merged)) {
        _state = _state.copyWith(
          values: List<int>.unmodifiable(merged.values),
          notes: List<int>.unmodifiable(merged.notes),
          redoStack: stack,
          undoStack: <BoardSnapshot>[..._state.undoStack, _snapshot()],
          clearHint: true,
        );
        return const <GameEvent>[GameEvent(GameEventType.redo)];
      }
    }
    return const <GameEvent>[];
  }

  bool _differs(BoardSnapshot other) {
    for (var cell = 0; cell < 81; cell++) {
      if (other.values[cell] != _state.values[cell] ||
          other.notes[cell] != _state.notes[cell]) {
        return true;
      }
    }
    return false;
  }

  List<GameEvent> fillNotes() {
    if (!_state.isPlaying) {
      return const <GameEvent>[];
    }
    final snapshot = _snapshot();
    final board = LogicBoard.fromValues(_trustedValues());
    final notes = List<int>.of(_state.notes);
    for (var cell = 0; cell < 81; cell++) {
      notes[cell] = _state.values[cell] == 0 ? board.candidates[cell] : 0;
    }
    _commit(snapshot, notes: notes);
    return const <GameEvent>[GameEvent(GameEventType.autoNotes)];
  }

  List<GameEvent> requestHint() {
    if (!_state.isPlaying) {
      return const <GameEvent>[];
    }
    final active = _state.activeHint;
    if (active != null) {
      return _revealHint(active);
    }
    final info = _findHint();
    if (info == null) {
      return const <GameEvent>[];
    }
    final firstTime = !_state.hintedCells.contains(info.cell);
    _state = _state.copyWith(
      activeHint: info,
      selected: info.cell,
      hintsUsed: _state.hintsUsed + (firstTime ? 1 : 0),
      hintedCells: firstTime
          ? <int>[..._state.hintedCells, info.cell]
          : _state.hintedCells,
    );
    return <GameEvent>[
      GameEvent(GameEventType.hint, cell: info.cell, digit: info.digit),
    ];
  }

  List<GameEvent> dismissHint() {
    if (_state.activeHint == null) {
      return const <GameEvent>[];
    }
    _state = _state.copyWith(clearHint: true);
    return const <GameEvent>[];
  }

  void tick() {
    if (_state.isPlaying) {
      _state = _state.copyWith(seconds: _state.seconds + 1);
    }
  }

  void pause() {
    if (_state.isPlaying) {
      _state = _state.copyWith(status: GameStatus.paused);
    }
  }

  void resume() {
    if (_state.status == GameStatus.paused) {
      _state = _state.copyWith(status: GameStatus.playing);
    }
  }

  List<GameEvent> _revealHint(HintInfo hint) {
    final snapshot = _snapshot();
    final values = List<int>.of(_state.values)..[hint.cell] = hint.digit;
    final notes = _cleanPeerNotes(_state.notes, hint.cell, hint.digit)
      ..[hint.cell] = 0;
    _commit(snapshot, values: values, notes: notes);
    return <GameEvent>[
      GameEvent(GameEventType.hintReveal, cell: hint.cell, digit: hint.digit),
      ..._afterCorrect(hint.cell, hint.digit),
    ];
  }

  List<GameEvent> _toggleNote(int cell, int digit) {
    if (_state.values[cell] != 0) {
      return const <GameEvent>[];
    }
    final snapshot = _snapshot();
    final notes = List<int>.of(_state.notes)
      ..[cell] = _state.notes[cell] ^ SudokuGeometry.bit(digit);
    _commit(snapshot, notes: notes);
    return <GameEvent>[
      GameEvent(GameEventType.noteToggle, cell: cell, digit: digit),
    ];
  }

  List<GameEvent> _place(int cell, int digit) {
    if (_state.values[cell] == digit) {
      return const <GameEvent>[];
    }
    final snapshot = _snapshot();
    final correct = _state.puzzle.solution[cell] == digit;
    final values = List<int>.of(_state.values)..[cell] = digit;
    var notes = List<int>.of(_state.notes)..[cell] = 0;
    if (correct) {
      notes = _cleanPeerNotes(notes, cell, digit);
    }
    _commit(snapshot, values: values, notes: notes);
    final events = <GameEvent>[
      GameEvent(GameEventType.place, cell: cell, digit: digit),
    ];
    if (!correct) {
      final mistakes = _state.mistakes + 1;
      _state = _state.copyWith(mistakes: mistakes);
      events.add(GameEvent(GameEventType.mistake, cell: cell, digit: digit));
      if (_state.maxMistakes > 0 && mistakes >= _state.maxMistakes) {
        _state = _state.copyWith(status: GameStatus.lost);
        events.add(const GameEvent(GameEventType.lost));
      }
      return events;
    }
    events.addAll(_afterCorrect(cell, digit));
    return events;
  }

  List<GameEvent> _afterCorrect(int cell, int digit) {
    final events = <GameEvent>[
      GameEvent(GameEventType.correct, cell: cell, digit: digit),
    ];
    final units = <int>[];
    final row = SudokuGeometry.row(cell);
    final col = SudokuGeometry.col(cell);
    final box = SudokuGeometry.box(cell);
    if (_unitSolved(SudokuGeometry.rows[row])) {
      units.add(row);
    }
    if (_unitSolved(SudokuGeometry.cols[col])) {
      units.add(9 + col);
    }
    if (_unitSolved(SudokuGeometry.boxes[box])) {
      units.add(18 + box);
    }
    if (units.isNotEmpty) {
      events.add(
        GameEvent(GameEventType.unitComplete, cell: cell, units: units),
      );
    }
    if (_state.correctCount(digit) == 9) {
      events.add(GameEvent(GameEventType.digitComplete, digit: digit));
    }
    if (_state.isSolved) {
      _state = _state.copyWith(status: GameStatus.won);
      events.add(const GameEvent(GameEventType.won));
    }
    return events;
  }

  bool _unitSolved(List<int> unit) {
    for (final cell in unit) {
      if (_state.values[cell] != _state.puzzle.solution[cell]) {
        return false;
      }
    }
    return true;
  }

  List<int> _cleanPeerNotes(List<int> notes, int cell, int digit) {
    final result = List<int>.of(notes);
    final mask = ~SudokuGeometry.bit(digit);
    for (final peer in SudokuGeometry.peers[cell]) {
      result[peer] &= mask;
    }
    return result;
  }

  BoardSnapshot _snapshot() {
    return BoardSnapshot(values: _state.values, notes: _state.notes);
  }

  void _commit(BoardSnapshot snapshot, {List<int>? values, List<int>? notes}) {
    final history = <BoardSnapshot>[..._state.undoStack, snapshot];
    final trimmed = history.length > historyLimit
        ? history.sublist(history.length - historyLimit)
        : history;
    _state = _state.copyWith(
      values: values == null ? null : List<int>.unmodifiable(values),
      notes: notes == null ? null : List<int>.unmodifiable(notes),
      undoStack: trimmed,
      redoStack: const <BoardSnapshot>[],
      clearHint: true,
    );
  }

  List<int> _trustedValues() {
    return <int>[
      for (var cell = 0; cell < 81; cell++)
        _state.values[cell] == _state.puzzle.solution[cell]
            ? _state.values[cell]
            : 0,
    ];
  }

  HintInfo? _findHint() {
    final trusted = _trustedValues();
    if (trusted.every((value) => value != 0)) {
      return null;
    }
    final board = LogicBoard.fromValues(trusted);
    final pre = <SudokuTechnique>[];
    for (var guard = 0; guard < 400 && !board.isSolved; guard++) {
      final step = LogicSolver.nextStep(board);
      if (step == null) {
        break;
      }
      if (step.isPlacement) {
        return HintInfo(
          cell: step.placeCell!,
          digit: step.placeDigit!,
          focusCells: step.focusCells,
          digitsMask: step.digitsMask,
          technique: step.technique,
          unitIndex: step.unitIndex,
          preTechniques: pre,
        );
      }
      if (!pre.contains(step.technique)) {
        pre.add(step.technique);
      }
      board.apply(step);
    }
    return _fallbackHint(trusted);
  }

  HintInfo? _fallbackHint(List<int> trusted) {
    final board = LogicBoard.fromValues(trusted);
    var best = -1;
    var bestCount = 10;
    for (var cell = 0; cell < 81; cell++) {
      if (trusted[cell] != 0) {
        continue;
      }
      final count = SudokuGeometry.popCount(board.candidates[cell]);
      if (count < bestCount) {
        best = cell;
        bestCount = count;
      }
    }
    if (best < 0) {
      return null;
    }
    final digit = _state.puzzle.solution[best];
    return HintInfo(
      cell: best,
      digit: digit,
      focusCells: <int>[best],
      digitsMask: SudokuGeometry.bit(digit),
    );
  }
}
