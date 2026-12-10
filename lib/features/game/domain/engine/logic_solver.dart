import 'logic_step.dart';
import 'sudoku_difficulty.dart';
import 'sudoku_geometry.dart';

class LogicBoard {
  LogicBoard.fromValues(List<int> source)
    : values = List<int>.of(source),
      candidates = List<int>.filled(81, 0) {
    for (var cell = 0; cell < 81; cell++) {
      if (values[cell] != 0) {
        candidates[cell] = SudokuGeometry.bit(values[cell]);
        continue;
      }
      var used = 0;
      for (final peer in SudokuGeometry.peers[cell]) {
        if (values[peer] != 0) {
          used |= SudokuGeometry.bit(values[peer]);
        }
      }
      candidates[cell] = SudokuGeometry.allDigits & ~used;
    }
  }

  final List<int> values;
  final List<int> candidates;

  bool get isSolved => values.every((value) => value != 0);

  bool get hasContradiction {
    for (var cell = 0; cell < 81; cell++) {
      if (values[cell] == 0 && candidates[cell] == 0) {
        return true;
      }
    }
    return false;
  }

  void apply(LogicStep step) {
    if (step.isPlacement) {
      final cell = step.placeCell!;
      final digit = step.placeDigit!;
      values[cell] = digit;
      candidates[cell] = SudokuGeometry.bit(digit);
      final bit = SudokuGeometry.bit(digit);
      for (final peer in SudokuGeometry.peers[cell]) {
        if (values[peer] == 0) {
          candidates[peer] &= ~bit;
        }
      }
      return;
    }
    step.eliminations.forEach((cell, mask) {
      candidates[cell] &= ~mask;
    });
  }
}

class LogicSolver {
  const LogicSolver._();

  static LogicStep? nextStep(LogicBoard board) {
    if (board.hasContradiction) {
      return null;
    }
    return _nakedSingle(board) ??
        _hiddenSingle(board) ??
        _pointing(board) ??
        _claiming(board) ??
        _nakedPair(board) ??
        _hiddenPair(board) ??
        _nakedTriple(board) ??
        _xWing(board) ??
        _xyWing(board);
  }

  static LogicReport grade(List<int> values) {
    final board = LogicBoard.fromValues(values);
    final used = <SudokuTechnique>{};
    var maxTier = 0;
    var steps = 0;
    while (!board.isSolved) {
      final step = nextStep(board);
      if (step == null) {
        return LogicReport(
          solved: false,
          maxTier: 3,
          stepCount: steps,
          techniques: used,
        );
      }
      used.add(step.technique);
      if (step.technique.tier > maxTier) {
        maxTier = step.technique.tier;
      }
      board.apply(step);
      steps++;
    }
    return LogicReport(
      solved: true,
      maxTier: maxTier,
      stepCount: steps,
      techniques: used,
    );
  }

  static LogicStep? _nakedSingle(LogicBoard board) {
    for (var cell = 0; cell < 81; cell++) {
      if (board.values[cell] != 0) {
        continue;
      }
      final mask = board.candidates[cell];
      if (SudokuGeometry.popCount(mask) == 1) {
        return LogicStep(
          technique: SudokuTechnique.nakedSingle,
          focusCells: <int>[cell],
          digitsMask: mask,
          placeCell: cell,
          placeDigit: SudokuGeometry.lowestDigit(mask),
        );
      }
    }
    return null;
  }

  static LogicStep? _hiddenSingle(LogicBoard board) {
    for (var unitIndex = 0; unitIndex < 27; unitIndex++) {
      final unit = SudokuGeometry.units[unitIndex];
      var placedMask = 0;
      for (final cell in unit) {
        if (board.values[cell] != 0) {
          placedMask |= SudokuGeometry.bit(board.values[cell]);
        }
      }
      for (var digit = 1; digit <= 9; digit++) {
        final bit = SudokuGeometry.bit(digit);
        if (placedMask & bit != 0) {
          continue;
        }
        var found = -1;
        var count = 0;
        for (final cell in unit) {
          if (board.values[cell] == 0 && board.candidates[cell] & bit != 0) {
            found = cell;
            count++;
          }
        }
        if (count == 1) {
          return LogicStep(
            technique: SudokuTechnique.hiddenSingle,
            focusCells: <int>[found],
            digitsMask: bit,
            placeCell: found,
            placeDigit: digit,
            unitIndex: unitIndex,
          );
        }
      }
    }
    return null;
  }

  static List<int> _cellsWith(LogicBoard board, List<int> unit, int bit) {
    return <int>[
      for (final cell in unit)
        if (board.values[cell] == 0 && board.candidates[cell] & bit != 0) cell,
    ];
  }

  static LogicStep? _pointing(LogicBoard board) {
    for (var boxIndex = 0; boxIndex < 9; boxIndex++) {
      final box = SudokuGeometry.boxes[boxIndex];
      for (var digit = 1; digit <= 9; digit++) {
        final bit = SudokuGeometry.bit(digit);
        final cells = _cellsWith(board, box, bit);
        if (cells.length < 2) {
          continue;
        }
        final sameRow = cells.every(
          (cell) => SudokuGeometry.row(cell) == SudokuGeometry.row(cells.first),
        );
        final sameCol = cells.every(
          (cell) => SudokuGeometry.col(cell) == SudokuGeometry.col(cells.first),
        );
        if (!sameRow && !sameCol) {
          continue;
        }
        final line = sameRow
            ? SudokuGeometry.rows[SudokuGeometry.row(cells.first)]
            : SudokuGeometry.cols[SudokuGeometry.col(cells.first)];
        final eliminations = <int, int>{};
        for (final cell in line) {
          if (SudokuGeometry.box(cell) == boxIndex) {
            continue;
          }
          if (board.values[cell] == 0 && board.candidates[cell] & bit != 0) {
            eliminations[cell] = bit;
          }
        }
        if (eliminations.isNotEmpty) {
          return LogicStep(
            technique: SudokuTechnique.pointing,
            focusCells: cells,
            digitsMask: bit,
            unitIndex: 18 + boxIndex,
            eliminations: eliminations,
          );
        }
      }
    }
    return null;
  }

  static LogicStep? _claiming(LogicBoard board) {
    for (var unitIndex = 0; unitIndex < 18; unitIndex++) {
      final line = SudokuGeometry.units[unitIndex];
      for (var digit = 1; digit <= 9; digit++) {
        final bit = SudokuGeometry.bit(digit);
        final cells = _cellsWith(board, line, bit);
        if (cells.length < 2) {
          continue;
        }
        final boxIndex = SudokuGeometry.box(cells.first);
        if (!cells.every((cell) => SudokuGeometry.box(cell) == boxIndex)) {
          continue;
        }
        final eliminations = <int, int>{};
        for (final cell in SudokuGeometry.boxes[boxIndex]) {
          if (line.contains(cell)) {
            continue;
          }
          if (board.values[cell] == 0 && board.candidates[cell] & bit != 0) {
            eliminations[cell] = bit;
          }
        }
        if (eliminations.isNotEmpty) {
          return LogicStep(
            technique: SudokuTechnique.claiming,
            focusCells: cells,
            digitsMask: bit,
            unitIndex: unitIndex,
            eliminations: eliminations,
          );
        }
      }
    }
    return null;
  }

  static LogicStep? _nakedPair(LogicBoard board) {
    for (var unitIndex = 0; unitIndex < 27; unitIndex++) {
      final unit = SudokuGeometry.units[unitIndex];
      final pairs = <int>[
        for (final cell in unit)
          if (board.values[cell] == 0 &&
              SudokuGeometry.popCount(board.candidates[cell]) == 2)
            cell,
      ];
      for (var i = 0; i < pairs.length; i++) {
        for (var j = i + 1; j < pairs.length; j++) {
          final mask = board.candidates[pairs[i]];
          if (mask != board.candidates[pairs[j]]) {
            continue;
          }
          final eliminations = <int, int>{};
          for (final cell in unit) {
            if (cell == pairs[i] || cell == pairs[j]) {
              continue;
            }
            if (board.values[cell] == 0 && board.candidates[cell] & mask != 0) {
              eliminations[cell] = board.candidates[cell] & mask;
            }
          }
          if (eliminations.isNotEmpty) {
            return LogicStep(
              technique: SudokuTechnique.nakedPair,
              focusCells: <int>[pairs[i], pairs[j]],
              digitsMask: mask,
              unitIndex: unitIndex,
              eliminations: eliminations,
            );
          }
        }
      }
    }
    return null;
  }

  static LogicStep? _hiddenPair(LogicBoard board) {
    for (var unitIndex = 0; unitIndex < 27; unitIndex++) {
      final unit = SudokuGeometry.units[unitIndex];
      for (var a = 1; a <= 8; a++) {
        final cellsA = _cellsWith(board, unit, SudokuGeometry.bit(a));
        if (cellsA.length != 2) {
          continue;
        }
        for (var b = a + 1; b <= 9; b++) {
          final cellsB = _cellsWith(board, unit, SudokuGeometry.bit(b));
          if (cellsB.length != 2 ||
              cellsB[0] != cellsA[0] ||
              cellsB[1] != cellsA[1]) {
            continue;
          }
          final keep = SudokuGeometry.bit(a) | SudokuGeometry.bit(b);
          final eliminations = <int, int>{};
          for (final cell in cellsA) {
            final extra = board.candidates[cell] & ~keep;
            if (extra != 0) {
              eliminations[cell] = extra;
            }
          }
          if (eliminations.isNotEmpty) {
            return LogicStep(
              technique: SudokuTechnique.hiddenPair,
              focusCells: cellsA,
              digitsMask: keep,
              unitIndex: unitIndex,
              eliminations: eliminations,
            );
          }
        }
      }
    }
    return null;
  }

  static LogicStep? _nakedTriple(LogicBoard board) {
    for (var unitIndex = 0; unitIndex < 27; unitIndex++) {
      final unit = SudokuGeometry.units[unitIndex];
      final pool = <int>[
        for (final cell in unit)
          if (board.values[cell] == 0 &&
              SudokuGeometry.popCount(board.candidates[cell]) <= 3)
            cell,
      ];
      for (var i = 0; i < pool.length; i++) {
        for (var j = i + 1; j < pool.length; j++) {
          for (var k = j + 1; k < pool.length; k++) {
            final union =
                board.candidates[pool[i]] |
                board.candidates[pool[j]] |
                board.candidates[pool[k]];
            if (SudokuGeometry.popCount(union) != 3) {
              continue;
            }
            final eliminations = <int, int>{};
            for (final cell in unit) {
              if (cell == pool[i] || cell == pool[j] || cell == pool[k]) {
                continue;
              }
              if (board.values[cell] == 0 &&
                  board.candidates[cell] & union != 0) {
                eliminations[cell] = board.candidates[cell] & union;
              }
            }
            if (eliminations.isNotEmpty) {
              return LogicStep(
                technique: SudokuTechnique.nakedTriple,
                focusCells: <int>[pool[i], pool[j], pool[k]],
                digitsMask: union,
                unitIndex: unitIndex,
                eliminations: eliminations,
              );
            }
          }
        }
      }
    }
    return null;
  }

  static LogicStep? _xWing(LogicBoard board) {
    for (var digit = 1; digit <= 9; digit++) {
      final bit = SudokuGeometry.bit(digit);
      for (final byRow in <bool>[true, false]) {
        final lines = byRow ? SudokuGeometry.rows : SudokuGeometry.cols;
        final cross = byRow ? SudokuGeometry.cols : SudokuGeometry.rows;
        final positions = <int, List<int>>{};
        for (var i = 0; i < 9; i++) {
          final cells = _cellsWith(board, lines[i], bit);
          if (cells.length == 2) {
            positions[i] = <int>[
              for (final cell in cells)
                byRow ? SudokuGeometry.col(cell) : SudokuGeometry.row(cell),
            ];
          }
        }
        final keys = positions.keys.toList();
        for (var x = 0; x < keys.length; x++) {
          for (var y = x + 1; y < keys.length; y++) {
            final first = positions[keys[x]]!;
            final second = positions[keys[y]]!;
            if (first[0] != second[0] || first[1] != second[1]) {
              continue;
            }
            final eliminations = <int, int>{};
            for (final crossIndex in first) {
              for (final cell in cross[crossIndex]) {
                final lineIndex = byRow
                    ? SudokuGeometry.row(cell)
                    : SudokuGeometry.col(cell);
                if (lineIndex == keys[x] || lineIndex == keys[y]) {
                  continue;
                }
                if (board.values[cell] == 0 &&
                    board.candidates[cell] & bit != 0) {
                  eliminations[cell] = bit;
                }
              }
            }
            if (eliminations.isNotEmpty) {
              final focus = <int>[
                for (final lineIndex in <int>[keys[x], keys[y]])
                  for (final crossIndex in first)
                    byRow
                        ? lineIndex * 9 + crossIndex
                        : crossIndex * 9 + lineIndex,
              ];
              return LogicStep(
                technique: SudokuTechnique.xWing,
                focusCells: focus,
                digitsMask: bit,
                eliminations: eliminations,
              );
            }
          }
        }
      }
    }
    return null;
  }

  static LogicStep? _xyWing(LogicBoard board) {
    for (var pivot = 0; pivot < 81; pivot++) {
      if (board.values[pivot] != 0 ||
          SudokuGeometry.popCount(board.candidates[pivot]) != 2) {
        continue;
      }
      final pivotMask = board.candidates[pivot];
      final wings = <int>[
        for (final peer in SudokuGeometry.peers[pivot])
          if (board.values[peer] == 0 &&
              SudokuGeometry.popCount(board.candidates[peer]) == 2 &&
              SudokuGeometry.popCount(board.candidates[peer] & pivotMask) == 1)
            peer,
      ];
      for (var i = 0; i < wings.length; i++) {
        for (var j = i + 1; j < wings.length; j++) {
          final a = board.candidates[wings[i]];
          final b = board.candidates[wings[j]];
          if (a & pivotMask == b & pivotMask) {
            continue;
          }
          final common = (a & ~pivotMask) & (b & ~pivotMask);
          if (SudokuGeometry.popCount(common) != 1) {
            continue;
          }
          if (SudokuGeometry.popCount(a | b | pivotMask) != 3) {
            continue;
          }
          final eliminations = <int, int>{};
          for (var cell = 0; cell < 81; cell++) {
            if (cell == wings[i] || cell == wings[j] || cell == pivot) {
              continue;
            }
            if (board.values[cell] == 0 &&
                board.candidates[cell] & common != 0 &&
                SudokuGeometry.arePeers(cell, wings[i]) &&
                SudokuGeometry.arePeers(cell, wings[j])) {
              eliminations[cell] = common;
            }
          }
          if (eliminations.isNotEmpty) {
            return LogicStep(
              technique: SudokuTechnique.xyWing,
              focusCells: <int>[pivot, wings[i], wings[j]],
              digitsMask: common,
              eliminations: eliminations,
            );
          }
        }
      }
    }
    return null;
  }
}
