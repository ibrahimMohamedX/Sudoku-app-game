import '../engine/sudoku_geometry.dart';
import '../engine/sudoku_puzzle.dart';
import 'hint_info.dart';

enum GameStatus { playing, paused, won, lost }

class BoardSnapshot {
  const BoardSnapshot({required this.values, required this.notes});

  final List<int> values;
  final List<int> notes;
}

class GameState {
  const GameState({
    required this.puzzle,
    required this.values,
    required this.notes,
    this.selected = -1,
    this.notesMode = false,
    this.mistakes = 0,
    this.maxMistakes = 3,
    this.hintsUsed = 0,
    this.revived = false,
    this.seconds = 0,
    this.status = GameStatus.playing,
    this.undoStack = const <BoardSnapshot>[],
    this.redoStack = const <BoardSnapshot>[],
    this.activeHint,
    this.hintedCells = const <int>[],
  });

  factory GameState.fresh(SudokuPuzzle puzzle, {int maxMistakes = 3}) {
    return GameState(
      puzzle: puzzle,
      values: List<int>.unmodifiable(puzzle.givens),
      notes: List<int>.filled(81, 0, growable: false),
      maxMistakes: maxMistakes,
    );
  }

  final SudokuPuzzle puzzle;
  final List<int> values;
  final List<int> notes;
  final int selected;
  final bool notesMode;
  final int mistakes;
  final int maxMistakes;
  final int hintsUsed;
  final bool revived;
  final int seconds;
  final GameStatus status;
  final List<BoardSnapshot> undoStack;
  final List<BoardSnapshot> redoStack;
  final HintInfo? activeHint;
  final List<int> hintedCells;

  bool get isPlaying => status == GameStatus.playing;

  bool get isFinished => status == GameStatus.won || status == GameStatus.lost;

  bool get canUndo => isPlaying && undoStack.any(_wouldChange);

  bool get canRedo => isPlaying && redoStack.any(_wouldChange);

  bool isLocked(int cell) => isGiven(cell) || isCorrectFilled(cell);

  BoardSnapshot merge(BoardSnapshot target) {
    final mergedValues = List<int>.of(target.values);
    final mergedNotes = List<int>.of(target.notes);
    for (var cell = 0; cell < 81; cell++) {
      if (isLocked(cell)) {
        mergedValues[cell] = values[cell];
        mergedNotes[cell] = 0;
      }
    }
    return BoardSnapshot(values: mergedValues, notes: mergedNotes);
  }

  bool _wouldChange(BoardSnapshot target) {
    final merged = merge(target);
    for (var cell = 0; cell < 81; cell++) {
      if (merged.values[cell] != values[cell] ||
          merged.notes[cell] != notes[cell]) {
        return true;
      }
    }
    return false;
  }

  bool isGiven(int cell) => puzzle.givens[cell] != 0;

  bool isWrong(int cell) {
    final value = values[cell];
    return value != 0 && value != puzzle.solution[cell];
  }

  bool isCorrectFilled(int cell) {
    return values[cell] != 0 && values[cell] == puzzle.solution[cell];
  }

  bool hasConflict(int cell) {
    final value = values[cell];
    if (value == 0) {
      return false;
    }
    for (final peer in SudokuGeometry.peers[cell]) {
      if (values[peer] == value) {
        return true;
      }
    }
    return false;
  }

  int correctCount(int digit) {
    var count = 0;
    for (var cell = 0; cell < 81; cell++) {
      if (values[cell] == digit && puzzle.solution[cell] == digit) {
        count++;
      }
    }
    return count;
  }

  int get filledCount => values.where((value) => value != 0).length;

  double get progress {
    var correct = 0;
    for (var cell = 0; cell < 81; cell++) {
      if (values[cell] == puzzle.solution[cell]) {
        correct++;
      }
    }
    return correct / 81;
  }

  bool get isSolved {
    for (var cell = 0; cell < 81; cell++) {
      if (values[cell] != puzzle.solution[cell]) {
        return false;
      }
    }
    return true;
  }

  GameState copyWith({
    List<int>? values,
    List<int>? notes,
    int? selected,
    bool? notesMode,
    int? mistakes,
    int? maxMistakes,
    int? hintsUsed,
    bool? revived,
    int? seconds,
    GameStatus? status,
    List<BoardSnapshot>? undoStack,
    List<BoardSnapshot>? redoStack,
    HintInfo? activeHint,
    List<int>? hintedCells,
    bool clearHint = false,
  }) {
    return GameState(
      puzzle: puzzle,
      values: values ?? this.values,
      notes: notes ?? this.notes,
      selected: selected ?? this.selected,
      notesMode: notesMode ?? this.notesMode,
      mistakes: mistakes ?? this.mistakes,
      maxMistakes: maxMistakes ?? this.maxMistakes,
      hintsUsed: hintsUsed ?? this.hintsUsed,
      revived: revived ?? this.revived,
      seconds: seconds ?? this.seconds,
      status: status ?? this.status,
      undoStack: undoStack ?? this.undoStack,
      redoStack: redoStack ?? this.redoStack,
      activeHint: clearHint ? null : (activeHint ?? this.activeHint),
      hintedCells: hintedCells ?? this.hintedCells,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'puzzle': puzzle.toJson(),
    'values': values.join(),
    'notes': notes.join(','),
    'selected': selected,
    'notesMode': notesMode,
    'mistakes': mistakes,
    'maxMistakes': maxMistakes,
    'hintsUsed': hintsUsed,
    'revived': revived,
    'seconds': seconds,
    'status': status.name,
    'hinted': hintedCells,
  };

  static GameState? fromJson(Object? json) {
    if (json is! Map) {
      return null;
    }
    final puzzle = SudokuPuzzle.fromJson(json['puzzle']);
    final rawValues = json['values'];
    final rawNotes = json['notes'];
    if (puzzle == null || rawValues is! String || rawNotes is! String) {
      return null;
    }
    if (rawValues.length != 81) {
      return null;
    }
    final values = <int>[];
    for (final unit in rawValues.codeUnits) {
      final digit = unit - 48;
      if (digit < 0 || digit > 9) {
        return null;
      }
      values.add(digit);
    }
    for (var cell = 0; cell < 81; cell++) {
      if (puzzle.givens[cell] != 0 && values[cell] != puzzle.givens[cell]) {
        return null;
      }
    }
    final noteParts = rawNotes.split(',');
    if (noteParts.length != 81) {
      return null;
    }
    final notes = <int>[];
    for (final part in noteParts) {
      final mask = int.tryParse(part);
      if (mask == null || mask < 0 || mask > SudokuGeometry.allDigits) {
        return null;
      }
      notes.add(mask);
    }
    final status = GameStatus.values.firstWhere(
      (value) => value.name == json['status'],
      orElse: () => GameStatus.playing,
    );
    final selected = json['selected'];
    final rawHinted = json['hinted'];
    final hinted = <int>[
      if (rawHinted is List)
        for (final item in rawHinted)
          if (item is int && item >= 0 && item < 81) item,
    ];
    return GameState(
      puzzle: puzzle,
      values: List<int>.unmodifiable(values),
      notes: List<int>.unmodifiable(notes),
      selected: selected is int && selected >= -1 && selected < 81
          ? selected
          : -1,
      notesMode: json['notesMode'] == true,
      mistakes: _intOr(json['mistakes'], 0),
      maxMistakes: _intOr(json['maxMistakes'], 3),
      hintsUsed: _intOr(json['hintsUsed'], 0),
      revived: json['revived'] == true,
      seconds: _intOr(json['seconds'], 0),
      status: status == GameStatus.paused ? GameStatus.playing : status,
      hintedCells: hinted,
    );
  }

  static int _intOr(Object? value, int fallback) {
    return value is int && value >= 0 ? value : fallback;
  }
}
