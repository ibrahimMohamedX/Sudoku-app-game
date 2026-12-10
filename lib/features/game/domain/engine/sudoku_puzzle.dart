import 'sudoku_difficulty.dart';

class SudokuPuzzle {
  const SudokuPuzzle({
    required this.givens,
    required this.solution,
    required this.difficulty,
    required this.seed,
  });

  final List<int> givens;
  final List<int> solution;
  final SudokuDifficulty difficulty;
  final int seed;

  int get clueCount => givens.where((value) => value != 0).length;

  Map<String, Object?> toJson() => <String, Object?>{
    'givens': givens.join(),
    'solution': solution.join(),
    'difficulty': difficulty.name,
    'seed': seed,
  };

  static SudokuPuzzle? fromJson(Object? json) {
    if (json is! Map) {
      return null;
    }
    final givens = _parse(json['givens']);
    final solution = _parse(json['solution']);
    final seed = json['seed'];
    if (givens == null || solution == null || seed is! int) {
      return null;
    }
    return SudokuPuzzle(
      givens: givens,
      solution: solution,
      difficulty: SudokuDifficulty.fromName(json['difficulty'] as String?),
      seed: seed,
    );
  }

  static List<int>? _parse(Object? raw) {
    if (raw is! String || raw.length != 81) {
      return null;
    }
    final result = <int>[];
    for (final unit in raw.codeUnits) {
      final digit = unit - 48;
      if (digit < 0 || digit > 9) {
        return null;
      }
      result.add(digit);
    }
    return result;
  }
}
