import '../engine/sudoku_difficulty.dart';

abstract final class Journey {
  static const int stages = 40;
  static const int zoneSize = 10;
  static const String _prefix = 'journey:';

  static String key(int stage) => '$_prefix$stage';

  static int? stageOf(String? key) {
    if (key == null || !key.startsWith(_prefix)) {
      return null;
    }
    final stage = int.tryParse(key.substring(_prefix.length));
    return stage != null && stage >= 0 && stage < stages ? stage : null;
  }

  static SudokuDifficulty difficultyOf(int stage) =>
      SudokuDifficulty.values[stage ~/ zoneSize];

  static int seedOf(int stage) => 5000 + stage;

  static bool isChallenge(int stage) => stage % 5 == 4;

  static int stars({
    required int mistakes,
    required int hints,
    required bool revived,
  }) {
    final slips = mistakes + hints;
    if (slips == 0 && !revived) {
      return 3;
    }
    return slips <= 2 ? 2 : 1;
  }
}
