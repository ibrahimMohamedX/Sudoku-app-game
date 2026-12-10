import 'package:flutter_test/flutter_test.dart';
import 'package:sudoku/features/game/domain/engine/logic_solver.dart';
import 'package:sudoku/features/game/domain/engine/sudoku_difficulty.dart';
import 'package:sudoku/features/game/domain/engine/sudoku_generator.dart';
import 'package:sudoku/features/game/domain/engine/sudoku_geometry.dart';
import 'package:sudoku/features/game/domain/engine/sudoku_solver.dart';

void main() {
  group('geometry', () {
    test('every cell has 20 peers', () {
      for (var cell = 0; cell < 81; cell++) {
        expect(SudokuGeometry.peers[cell].length, 20);
        expect(SudokuGeometry.peers[cell], isNot(contains(cell)));
      }
    });

    test('there are 27 units of 9 cells', () {
      expect(SudokuGeometry.units.length, 27);
      for (final unit in SudokuGeometry.units) {
        expect(unit.toSet().length, 9);
      }
    });
  });

  group('solver', () {
    test('rejects duplicate givens', () {
      final grid = List<int>.filled(81, 0)
        ..[0] = 5
        ..[1] = 5;
      expect(SudokuSolver.isValidGivens(grid), isFalse);
      expect(SudokuSolver.countSolutions(grid), 0);
    });

    test('empty grid has many solutions and solves to a valid grid', () {
      final empty = List<int>.filled(81, 0);
      expect(SudokuSolver.countSolutions(empty, limit: 2), 2);
      final solved = SudokuSolver.solve(empty)!;
      expect(SudokuSolver.isComplete(solved), isTrue);
    });
  });

  group('generator', () {
    for (final difficulty in SudokuDifficulty.values) {
      test('${difficulty.name} puzzles are valid and unique', () {
        for (var i = 0; i < 8; i++) {
          final puzzle = SudokuGenerator.generate(difficulty, seed: 900 + i);
          expect(SudokuSolver.countSolutions(puzzle.givens), 1);
          expect(SudokuSolver.solve(puzzle.givens), puzzle.solution);
          for (var cell = 0; cell < 81; cell++) {
            if (puzzle.givens[cell] != 0) {
              expect(puzzle.givens[cell], puzzle.solution[cell]);
            }
          }
        }
      });
    }

    test('same seed yields the same puzzle', () {
      final a = SudokuGenerator.generate(SudokuDifficulty.hard, seed: 77);
      final b = SudokuGenerator.generate(SudokuDifficulty.hard, seed: 77);
      expect(a.givens, b.givens);
    });

    test('easy puzzles are solvable with singles only', () {
      final puzzle = SudokuGenerator.generate(SudokuDifficulty.easy, seed: 5);
      final report = LogicSolver.grade(puzzle.givens);
      expect(report.solved, isTrue);
      expect(report.maxTier, 0);
    });
  });
}
