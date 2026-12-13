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
    this.pointsEarned = 0,
    this.rating = 0,
  });

  final bool won;
  final SudokuDifficulty difficulty;
  final int seconds;
  final int mistakes;
  final int hintsUsed;
  final bool isNewBest;
  final int streak;
  final int pointsEarned;
  final int rating;
}
