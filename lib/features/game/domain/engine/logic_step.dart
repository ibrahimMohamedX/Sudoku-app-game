import 'sudoku_difficulty.dart';

class LogicStep {
  const LogicStep({
    required this.technique,
    required this.focusCells,
    required this.digitsMask,
    this.placeCell,
    this.placeDigit,
    this.unitIndex = -1,
    this.eliminations = const <int, int>{},
  });

  final SudokuTechnique technique;
  final List<int> focusCells;
  final int digitsMask;
  final int? placeCell;
  final int? placeDigit;
  final int unitIndex;
  final Map<int, int> eliminations;

  bool get isPlacement => placeCell != null && placeDigit != null;
}

class LogicReport {
  const LogicReport({
    required this.solved,
    required this.maxTier,
    required this.stepCount,
    required this.techniques,
  });

  final bool solved;
  final int maxTier;
  final int stepCount;
  final Set<SudokuTechnique> techniques;

  SudokuDifficulty get difficulty {
    if (!solved || maxTier >= 3) {
      return SudokuDifficulty.expert;
    }
    return switch (maxTier) {
      0 => SudokuDifficulty.easy,
      1 => SudokuDifficulty.medium,
      _ => SudokuDifficulty.hard,
    };
  }
}
