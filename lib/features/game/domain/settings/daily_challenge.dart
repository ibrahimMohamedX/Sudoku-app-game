import '../engine/sudoku_difficulty.dart';

abstract final class DailyChallenge {
  static String keyFor(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}$month$day';
  }

  static int seedFor(DateTime date) {
    return int.parse(keyFor(date)) * 31 + 7;
  }

  static SudokuDifficulty difficultyFor(DateTime date) {
    return switch (date.weekday) {
      DateTime.monday || DateTime.tuesday => SudokuDifficulty.easy,
      DateTime.wednesday || DateTime.thursday => SudokuDifficulty.medium,
      DateTime.friday || DateTime.saturday => SudokuDifficulty.hard,
      _ => SudokuDifficulty.expert,
    };
  }
}
