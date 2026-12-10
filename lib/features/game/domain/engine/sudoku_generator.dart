import 'dart:math';

import 'logic_solver.dart';
import 'sudoku_difficulty.dart';
import 'sudoku_geometry.dart';
import 'sudoku_puzzle.dart';
import 'sudoku_solver.dart';

class SudokuGenerator {
  const SudokuGenerator._();

  static const int maxAttempts = 200;

  static SudokuPuzzle generate(SudokuDifficulty difficulty, {int? seed}) {
    final baseSeed = seed ?? DateTime.now().microsecondsSinceEpoch & 0x7FFFFFFF;
    SudokuPuzzle? closest;
    var closestGap = 99;
    for (var attempt = 0; attempt < maxAttempts; attempt++) {
      final random = Random(baseSeed + attempt * 7919);
      final solution = SudokuSolver.solve(
        List<int>.filled(81, 0),
        random: random,
      )!;
      final givens = _dig(solution, difficulty, random);
      final graded = LogicSolver.grade(givens).difficulty;
      final puzzle = SudokuPuzzle(
        givens: givens,
        solution: solution,
        difficulty: graded,
        seed: baseSeed + attempt * 7919,
      );
      if (graded == difficulty) {
        return puzzle;
      }
      final delta = graded.index - difficulty.index;
      final gap = delta < 0 ? -delta : delta * 2;
      if (gap < closestGap) {
        closest = puzzle;
        closestGap = gap;
      }
    }
    return closest!;
  }

  static List<int> _dig(
    List<int> solution,
    SudokuDifficulty difficulty,
    Random random,
  ) {
    final givens = List<int>.of(solution);
    final order = List<int>.generate(41, (i) => i)..shuffle(random);
    final target =
        difficulty.minClues +
        random.nextInt(difficulty.maxClues - difficulty.minClues + 1);
    var clues = 81;
    for (final cell in order) {
      final mirror = SudokuGeometry.mirror(cell);
      final removedCells = cell == mirror ? <int>[cell] : <int>[cell, mirror];
      final saved = <int>[for (final c in removedCells) givens[c]];
      for (final c in removedCells) {
        givens[c] = 0;
      }
      var keep = SudokuSolver.countSolutions(givens) == 1;
      var graded = SudokuDifficulty.easy;
      if (keep) {
        graded = LogicSolver.grade(givens).difficulty;
        keep = graded.index <= difficulty.index;
      }
      if (!keep) {
        for (var i = 0; i < removedCells.length; i++) {
          givens[removedCells[i]] = saved[i];
        }
        continue;
      }
      clues -= removedCells.length;
      final limit = difficulty == SudokuDifficulty.hard
          ? difficulty.maxClues
          : target;
      if (graded == difficulty && clues <= limit) {
        break;
      }
    }
    return givens;
  }
}
