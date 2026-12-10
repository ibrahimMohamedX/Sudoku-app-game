import 'dart:math';

import 'package:sudoku/features/game/domain/engine/logic_solver.dart';
import 'package:sudoku/features/game/domain/engine/sudoku_difficulty.dart';
import 'package:sudoku/features/game/domain/engine/sudoku_generator.dart';
import 'package:sudoku/features/game/domain/engine/sudoku_solver.dart';

void main(List<String> args) {
  final perLevel = args.isEmpty ? 5 : int.parse(args.first);
  var failures = 0;
  for (final difficulty in SudokuDifficulty.values) {
    final watch = Stopwatch()..start();
    var matched = 0;
    var clueSum = 0;
    for (var i = 0; i < perLevel; i++) {
      final puzzle = SudokuGenerator.generate(difficulty, seed: 1000 + i * 31);
      final unique = SudokuSolver.countSolutions(puzzle.givens) == 1;
      final solved = SudokuSolver.solve(puzzle.givens);
      final consistent =
          solved != null &&
          List<int>.generate(
                81,
                (c) => solved[c] == puzzle.solution[c] ? 0 : 1,
              ).reduce((a, b) => a + b) ==
              0;
      final givensMatch =
          List<int>.generate(
            81,
            (c) =>
                puzzle.givens[c] == 0 || puzzle.givens[c] == puzzle.solution[c]
                ? 0
                : 1,
          ).reduce((a, b) => a + b) ==
          0;
      if (!unique || !consistent || !givensMatch) {
        failures++;
        print(
          'FAIL ${difficulty.name} seed=${puzzle.seed} unique=$unique '
          'consistent=$consistent givens=$givensMatch',
        );
      }
      if (puzzle.difficulty == difficulty) {
        matched++;
      }
      clueSum += puzzle.clueCount;
    }
    watch.stop();
    print(
      '${difficulty.name}: $perLevel puzzles, graded as requested '
      '$matched/$perLevel, avg clues ${(clueSum / perLevel).toStringAsFixed(1)}, '
      '${(watch.elapsedMilliseconds / perLevel).toStringAsFixed(0)} ms each',
    );
  }
  final random = Random(7);
  var solverRuns = 0;
  for (var i = 0; i < 200; i++) {
    final full = SudokuSolver.solve(List<int>.filled(81, 0), random: random)!;
    if (!SudokuSolver.isComplete(full)) {
      failures++;
      print('FAIL full grid invalid');
    }
    solverRuns++;
  }
  final empty = LogicSolver.grade(List<int>.filled(81, 0));
  print(
    'full grids valid: $solverRuns, empty-grid logic solved=${empty.solved}',
  );
  print(
    failures == 0 ? 'ENGINE CHECK PASSED' : 'ENGINE CHECK FAILED: $failures',
  );
}
