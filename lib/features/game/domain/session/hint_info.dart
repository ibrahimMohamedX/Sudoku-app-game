import '../engine/sudoku_difficulty.dart';

class HintInfo {
  const HintInfo({
    required this.cell,
    required this.digit,
    required this.focusCells,
    required this.digitsMask,
    this.technique,
    this.unitIndex = -1,
    this.preTechniques = const <SudokuTechnique>[],
  });

  final int cell;
  final int digit;
  final List<int> focusCells;
  final int digitsMask;
  final SudokuTechnique? technique;
  final int unitIndex;
  final List<SudokuTechnique> preTechniques;

  bool get isFallback => technique == null;
}
