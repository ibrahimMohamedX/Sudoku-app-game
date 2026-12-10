import '../engine/sudoku_difficulty.dart';

class LevelStats {
  const LevelStats({
    this.played = 0,
    this.won = 0,
    this.bestSeconds,
    this.totalSeconds = 0,
  });

  final int played;
  final int won;
  final int? bestSeconds;
  final int totalSeconds;

  int get averageSeconds => won == 0 ? 0 : totalSeconds ~/ won;

  double get winRate => played == 0 ? 0 : won / played;

  Map<String, Object?> toJson() => <String, Object?>{
    'played': played,
    'won': won,
    'best': bestSeconds,
    'total': totalSeconds,
  };

  static LevelStats fromJson(Object? json) {
    if (json is! Map) {
      return const LevelStats();
    }
    final best = json['best'];
    return LevelStats(
      played: _count(json['played']),
      won: _count(json['won']),
      bestSeconds: best is int && best > 0 ? best : null,
      totalSeconds: _count(json['total']),
    );
  }

  static int _count(Object? value) => value is int && value >= 0 ? value : 0;
}

class GameStats {
  const GameStats({
    this.levels = const <SudokuDifficulty, LevelStats>{},
    this.currentStreak = 0,
    this.bestStreak = 0,
    this.dailyDone = const <String>[],
  });

  final Map<SudokuDifficulty, LevelStats> levels;
  final int currentStreak;
  final int bestStreak;
  final List<String> dailyDone;

  LevelStats of(SudokuDifficulty difficulty) {
    return levels[difficulty] ?? const LevelStats();
  }

  int get totalPlayed =>
      levels.values.fold(0, (sum, item) => sum + item.played);

  int get totalWon => levels.values.fold(0, (sum, item) => sum + item.won);

  bool isDailyDone(String key) => dailyDone.contains(key);

  GameStats recordResult({
    required SudokuDifficulty difficulty,
    required bool won,
    required int seconds,
    required int hintsUsed,
    String? dailyKey,
  }) {
    final current = of(difficulty);
    final best = current.bestSeconds;
    final improved = won && hintsUsed == 0 && (best == null || seconds < best);
    final updated = LevelStats(
      played: current.played + 1,
      won: current.won + (won ? 1 : 0),
      bestSeconds: improved ? seconds : best,
      totalSeconds: current.totalSeconds + (won ? seconds : 0),
    );
    final streak = won ? currentStreak + 1 : 0;
    final done = won && dailyKey != null && !dailyDone.contains(dailyKey)
        ? <String>[...dailyDone, dailyKey]
        : dailyDone;
    return GameStats(
      levels: <SudokuDifficulty, LevelStats>{...levels, difficulty: updated},
      currentStreak: streak,
      bestStreak: streak > bestStreak ? streak : bestStreak,
      dailyDone: done.length > 400 ? done.sublist(done.length - 400) : done,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'levels': <String, Object?>{
      for (final entry in levels.entries) entry.key.name: entry.value.toJson(),
    },
    'streak': currentStreak,
    'bestStreak': bestStreak,
    'daily': dailyDone,
  };

  static GameStats fromJson(Object? json) {
    if (json is! Map) {
      return const GameStats();
    }
    final levels = <SudokuDifficulty, LevelStats>{};
    final raw = json['levels'];
    if (raw is Map) {
      for (final difficulty in SudokuDifficulty.values) {
        if (raw.containsKey(difficulty.name)) {
          levels[difficulty] = LevelStats.fromJson(raw[difficulty.name]);
        }
      }
    }
    final daily = json['daily'];
    final streak = json['streak'];
    final bestStreak = json['bestStreak'];
    return GameStats(
      levels: levels,
      currentStreak: streak is int && streak >= 0 ? streak : 0,
      bestStreak: bestStreak is int && bestStreak >= 0 ? bestStreak : 0,
      dailyDone: daily is List
          ? <String>[...daily.whereType<String>()]
          : const <String>[],
    );
  }
}
