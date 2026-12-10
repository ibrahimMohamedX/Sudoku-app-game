import 'dart:convert';
import 'dart:math';

import 'package:sudoku/features/game/domain/engine/sudoku_difficulty.dart';
import 'package:sudoku/features/game/domain/engine/sudoku_generator.dart';
import 'package:sudoku/features/game/domain/session/game_event.dart';
import 'package:sudoku/features/game/domain/session/game_session.dart';
import 'package:sudoku/features/game/domain/session/game_state.dart';

int failures = 0;

void check(bool condition, String label) {
  if (!condition) {
    failures++;
    print('FAIL: $label');
  }
}

void main() {
  final puzzle = SudokuGenerator.generate(SudokuDifficulty.medium, seed: 42);
  final empty = <int>[
    for (var i = 0; i < 81; i++)
      if (puzzle.givens[i] == 0) i,
  ];

  final a = GameSession.start(puzzle);
  a.select(empty.first);
  final cell = empty.first;
  final right = puzzle.solution[cell];
  final wrong = right == 9 ? 1 : right + 1;
  var events = a.input(wrong);
  check(
    events.any((e) => e.type == GameEventType.mistake),
    'wrong digit raises mistake',
  );
  check(a.state.mistakes == 1, 'mistake counted once');
  check(a.state.isWrong(cell), 'wrong cell flagged');
  events = a.input(right);
  check(
    events.any((e) => e.type == GameEventType.correct),
    'correct digit accepted',
  );
  check(a.state.mistakes == 1, 'correct entry does not add mistake');
  check(
    a.undo().isNotEmpty && a.state.values[cell] == wrong,
    'undo restores wrong value',
  );
  check(a.redo().isNotEmpty && a.state.values[cell] == right, 'redo reapplies');

  a.select(empty[1]);
  a.toggleNotesMode();
  a.input(3);
  a.input(5);
  check(a.state.notes[empty[1]] == ((1 << 2) | (1 << 4)), 'notes toggled on');
  a.input(3);
  check(a.state.notes[empty[1]] == (1 << 4), 'note toggled off');
  a.toggleNotesMode();

  final given = [
    for (var i = 0; i < 81; i++)
      if (puzzle.givens[i] != 0) i,
  ].first;
  a.select(given);
  check(a.input(1).isEmpty && a.erase().isEmpty, 'givens are immutable');

  final b = GameSession.start(puzzle, maxMistakes: 2);
  b.select(empty.first);
  b.input(wrong);
  b.select(empty[2]);
  final w2 = puzzle.solution[empty[2]] == 9 ? 1 : puzzle.solution[empty[2]] + 1;
  events = b.input(w2);
  check(b.state.status == GameStatus.lost, 'mistake limit loses game');
  check(events.any((e) => e.type == GameEventType.lost), 'lost event emitted');

  final c = GameSession.start(puzzle);
  var hintErrors = 0;
  var hintCount = 0;
  while (!c.state.isFinished) {
    final shown = c.requestHint();
    if (shown.isEmpty) {
      break;
    }
    final info = c.state.activeHint!;
    if (info.digit != puzzle.solution[info.cell]) {
      hintErrors++;
    }
    c.requestHint();
    hintCount++;
    if (hintCount > 90) {
      break;
    }
  }
  check(hintErrors == 0, 'every hint digit matches solution');
  check(
    c.state.status == GameStatus.won,
    'game solved purely by hints ($hintCount hints)',
  );

  final d = GameSession.start(puzzle);
  d.select(empty.first);
  d.input(puzzle.solution[empty.first]);
  d.toggleNotesMode();
  d.select(empty[3]);
  d.input(4);
  final restored = GameState.fromJson(jsonDecode(jsonEncode(d.state.toJson())));
  check(restored != null, 'state JSON round trip parses');
  if (restored != null) {
    check(
      restored.values.join() == d.state.values.join(),
      'values survive persistence',
    );
    check(
      restored.notes.join() == d.state.notes.join(),
      'notes survive persistence',
    );
    check(
      restored.puzzle.solution.join() == puzzle.solution.join(),
      'puzzle survives persistence',
    );
  }
  check(
    GameState.fromJson(<String, Object?>{'puzzle': 'bad'}) == null,
    'corrupt save rejected',
  );

  final random = Random(5);
  final f = GameSession.start(puzzle, maxMistakes: 0);
  for (var i = 0; i < 4000; i++) {
    f.select(random.nextInt(81));
    final op = random.nextInt(8);
    if (op < 4) {
      f.input(1 + random.nextInt(9));
    } else if (op == 4) {
      f.erase();
    } else if (op == 5) {
      f.undo();
    } else if (op == 6) {
      f.redo();
    } else {
      f.toggleNotesMode();
    }
    for (var k = 0; k < 81; k++) {
      if (puzzle.givens[k] != 0 && f.state.values[k] != puzzle.givens[k]) {
        check(false, 'given overwritten during fuzz');
        break;
      }
    }
    if (f.state.isFinished) {
      break;
    }
  }

  final auto = GameSession.start(puzzle);
  auto.fillNotes();
  var notesOk = true;
  for (final k in empty) {
    if (auto.state.notes[k] & (1 << (puzzle.solution[k] - 1)) == 0) {
      notesOk = false;
    }
  }
  check(notesOk, 'auto notes always contain the true digit');

  print(
    failures == 0 ? 'SESSION CHECK PASSED' : 'SESSION CHECK FAILED: $failures',
  );
}
