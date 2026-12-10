import '../../domain/engine/sudoku_difficulty.dart';

class GameResult {
  const GameResult({
    required this.won,
    required this.difficulty,
    required this.seconds,
    required this.mistakes,
    required this.hintsUsed,
    required this.isNewBest,
    required this.streak,
  });

  final bool won;
  final SudokuDifficulty difficulty;
  final int seconds;
  final int mistakes;
  final int hintsUsed;
  final bool isNewBest;
  final int streak;
}
