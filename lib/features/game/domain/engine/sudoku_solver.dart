import 'dart:math';

import 'sudoku_geometry.dart';

class SudokuSolver {
  const SudokuSolver._();

  static List<int>? solve(List<int> grid, {Random? random}) {
    final state = _State.from(grid);
    if (state == null) {
      return null;
    }
    final solutions = <List<int>>[];
    _search(state, solutions, 1, random);
    return solutions.isEmpty ? null : solutions.first;
  }

  static int countSolutions(List<int> grid, {int limit = 2}) {
    final state = _State.from(grid);
    if (state == null) {
      return 0;
    }
    final solutions = <List<int>>[];
    _search(state, solutions, limit, null);
    return solutions.length;
  }

  static bool hasUniqueSolution(List<int> grid) => countSolutions(grid) == 1;

  static bool isValidGivens(List<int> grid) => _State.from(grid) != null;

  static bool isComplete(List<int> grid) {
    if (grid.length != 81) {
      return false;
    }
    final state = _State.from(grid);
    if (state == null) {
      return false;
    }
    return state.filled == 81;
  }

  static void _search(
    _State state,
    List<List<int>> solutions,
    int limit,
    Random? random,
  ) {
    if (solutions.length >= limit) {
      return;
    }
    var best = -1;
    var bestMask = 0;
    var bestCount = 10;
    for (var cell = 0; cell < 81; cell++) {
      if (state.cells[cell] != 0) {
        continue;
      }
      final mask = state.candidates(cell);
      final count = SudokuGeometry.popCount(mask);
      if (count == 0) {
        return;
      }
      if (count < bestCount) {
        best = cell;
        bestMask = mask;
        bestCount = count;
        if (count == 1) {
          break;
        }
      }
    }
    if (best == -1) {
      solutions.add(List<int>.of(state.cells));
      return;
    }
    final digits = SudokuGeometry.digitsOf(bestMask);
    if (random != null) {
      digits.shuffle(random);
    }
    for (final digit in digits) {
      state.place(best, digit);
      _search(state, solutions, limit, random);
      state.remove(best, digit);
      if (solutions.length >= limit) {
        return;
      }
    }
  }
}

class _State {
  _State._();

  final List<int> cells = List<int>.filled(81, 0);
  final List<int> rowMask = List<int>.filled(9, 0);
  final List<int> colMask = List<int>.filled(9, 0);
  final List<int> boxMask = List<int>.filled(9, 0);
  int filled = 0;

  static _State? from(List<int> grid) {
    if (grid.length != 81) {
      return null;
    }
    final state = _State._();
    for (var cell = 0; cell < 81; cell++) {
      final digit = grid[cell];
      if (digit == 0) {
        continue;
      }
      if (digit < 0 || digit > 9) {
        return null;
      }
      final bit = SudokuGeometry.bit(digit);
      final used =
          state.rowMask[SudokuGeometry.row(cell)] |
          state.colMask[SudokuGeometry.col(cell)] |
          state.boxMask[SudokuGeometry.box(cell)];
      if (used & bit != 0) {
        return null;
      }
      state.place(cell, digit);
    }
    return state;
  }

  int candidates(int cell) {
    final used =
        rowMask[SudokuGeometry.row(cell)] |
        colMask[SudokuGeometry.col(cell)] |
        boxMask[SudokuGeometry.box(cell)];
    return SudokuGeometry.allDigits & ~used;
  }

  void place(int cell, int digit) {
    final bit = SudokuGeometry.bit(digit);
    cells[cell] = digit;
    rowMask[SudokuGeometry.row(cell)] |= bit;
    colMask[SudokuGeometry.col(cell)] |= bit;
    boxMask[SudokuGeometry.box(cell)] |= bit;
    filled++;
  }

  void remove(int cell, int digit) {
    final bit = SudokuGeometry.bit(digit);
    cells[cell] = 0;
    rowMask[SudokuGeometry.row(cell)] &= ~bit;
    colMask[SudokuGeometry.col(cell)] &= ~bit;
    boxMask[SudokuGeometry.box(cell)] &= ~bit;
    filled--;
  }
}
