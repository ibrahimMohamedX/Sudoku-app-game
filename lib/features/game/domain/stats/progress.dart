import '../engine/sudoku_difficulty.dart';
import 'game_stats.dart';

class GameRecord {
  const GameRecord({
    required this.won,
    required this.seconds,
    required this.mistakes,
    required this.hints,
  });

  final bool won;
  final int seconds;
  final int mistakes;
  final int hints;

  List<int> toJson() => <int>[won ? 1 : 0, seconds, mistakes, hints];

  static GameRecord? fromJson(Object? json) {
    if (json is! List || json.length != 4 || json.any((v) => v is! int)) {
      return null;
    }
    return GameRecord(
      won: json[0] == 1,
      seconds: json[1] as int,
      mistakes: json[2] as int,
      hints: json[3] as int,
    );
  }
}

abstract final class Progress {
  static const int achievementReward = 50;
  static const int xpPerLevel = 500;

  static int xp(GameStats stats) => SudokuDifficulty.values.fold(
    0,
    (total, d) => total + stats.of(d).won * (d.index + 1) * 100,
  );

  static Map<String, bool> achievements(
    GameStats stats,
    List<GameRecord> history,
    List<int> journeyStars,
  ) {
    final wins = SudokuDifficulty.values.fold(
      0,
      (total, d) => total + stats.of(d).won,
    );
    return <String, bool>{
      'first': wins >= 1,
      'ten': wins >= 10,
      'fifty': wins >= 50,
      'streak': stats.bestStreak >= 5,
      'flawless': history.any((r) => r.won && r.mistakes + r.hints == 0),
      'expert': stats.of(SudokuDifficulty.expert).won >= 1,
      'daily': stats.dailyDone.length >= 7,
      'journey': journeyStars.where((s) => s > 0).length >= 10,
    };
  }
}
