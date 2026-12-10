import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:sudoku/features/game/domain/engine/sudoku_difficulty.dart';
import 'package:sudoku/features/game/domain/engine/sudoku_generator.dart';
import 'package:sudoku/features/game/domain/engine/sudoku_puzzle.dart';
import 'package:sudoku/features/game/domain/session/game_event.dart';
import 'package:sudoku/features/game/domain/session/game_session.dart';
import 'package:sudoku/features/game/domain/session/game_state.dart';

void main() {
  late SudokuPuzzle puzzle;
  late List<int> empty;

  setUp(() {
    puzzle = SudokuGenerator.generate(SudokuDifficulty.medium, seed: 42);
    empty = <int>[
      for (var i = 0; i < 81; i++)
        if (puzzle.givens[i] == 0) i,
    ];
  });

  int wrongFor(int cell) {
    final right = puzzle.solution[cell];
    return right == 9 ? 1 : right + 1;
  }

  test('wrong digit counts a mistake and correct digit does not', () {
    final session = GameSession.start(puzzle)..select(empty.first);
    final bad = session.input(wrongFor(empty.first));
    expect(bad.any((e) => e.type == GameEventType.mistake), isTrue);
    expect(session.state.mistakes, 1);
    expect(session.state.isWrong(empty.first), isTrue);
    session.input(puzzle.solution[empty.first]);
    expect(session.state.mistakes, 1);
    expect(session.state.isWrong(empty.first), isFalse);
  });

  test('undo and redo restore the board', () {
    final session = GameSession.start(puzzle)..select(empty.first);
    final right = puzzle.solution[empty.first];
    session.input(right);
    session.undo();
    expect(session.state.values[empty.first], 0);
    session.redo();
    expect(session.state.values[empty.first], right);
  });

  test('notes toggle and are cleared from peers on a correct entry', () {
    final session = GameSession.start(puzzle)
      ..select(empty[1])
      ..toggleNotesMode()
      ..input(3);
    expect(session.state.notes[empty[1]], 1 << 2);
    session.input(3);
    expect(session.state.notes[empty[1]], 0);
  });

  test('givens cannot be changed', () {
    final given = puzzle.givens.indexWhere((value) => value != 0);
    final session = GameSession.start(puzzle)..select(given);
    expect(session.input(1), isEmpty);
    expect(session.erase(), isEmpty);
  });

  test('mistake limit ends the game', () {
    final session = GameSession.start(puzzle, maxMistakes: 2)
      ..select(empty[0])
      ..input(wrongFor(empty[0]))
      ..select(empty[1]);
    final events = session.input(wrongFor(empty[1]));
    expect(session.state.status, GameStatus.lost);
    expect(events.any((e) => e.type == GameEventType.lost), isTrue);
  });

  test('hints are always correct and can finish the puzzle', () {
    final session = GameSession.start(puzzle);
    var guard = 0;
    while (!session.state.isFinished && guard++ < 90) {
      session.requestHint();
      final hint = session.state.activeHint!;
      expect(hint.digit, puzzle.solution[hint.cell]);
      session.requestHint();
    }
    expect(session.state.status, GameStatus.won);
  });

  test('state survives a JSON round trip and corrupt data is rejected', () {
    final session = GameSession.start(puzzle)
      ..select(empty.first)
      ..input(puzzle.solution[empty.first]);
    final restored = GameState.fromJson(
      jsonDecode(jsonEncode(session.state.toJson())),
    );
    expect(restored, isNotNull);
    expect(restored!.values, session.state.values);
    expect(restored.puzzle.solution, puzzle.solution);
    expect(GameState.fromJson(<String, Object?>{'puzzle': 'bad'}), isNull);
  });
}
