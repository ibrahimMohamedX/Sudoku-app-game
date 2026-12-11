import 'dart:convert';

import 'package:sudoku/features/game/domain/engine/sudoku_difficulty.dart';
import 'package:sudoku/features/game/domain/engine/sudoku_generator.dart';
import 'package:sudoku/features/game/domain/settings/daily_challenge.dart';
import 'package:sudoku/features/game/domain/settings/game_settings.dart';
import 'package:sudoku/features/game/domain/stats/game_stats.dart';

int failures = 0;

void check(bool ok, String label) {
  if (!ok) {
    failures++;
    print('FAIL: $label');
  }
}

void main() {
  var stats = const GameStats();
  stats = stats.recordResult(
    difficulty: SudokuDifficulty.easy,
    won: true,
    seconds: 300,
    hintsUsed: 0,
    dailyKey: '20261209',
  );
  stats = stats.recordResult(
    difficulty: SudokuDifficulty.easy,
    won: true,
    seconds: 200,
    hintsUsed: 2,
  );
  check(
    stats.of(SudokuDifficulty.easy).bestSeconds == 300,
    'hinted win does not set best time',
  );
  stats = stats.recordResult(
    difficulty: SudokuDifficulty.easy,
    won: true,
    seconds: 250,
    hintsUsed: 0,
  );
  check(
    stats.of(SudokuDifficulty.easy).bestSeconds == 250,
    'clean faster win sets best',
  );
  check(
    stats.currentStreak == 3 && stats.bestStreak == 3,
    'streak counts wins',
  );
  stats = stats.recordResult(
    difficulty: SudokuDifficulty.hard,
    won: false,
    seconds: 90,
    hintsUsed: 0,
  );
  check(
    stats.currentStreak == 0 && stats.bestStreak == 3,
    'loss resets streak only',
  );
  check(stats.totalPlayed == 4 && stats.totalWon == 3, 'totals');
  check(stats.isDailyDone('20261209'), 'daily recorded');
  final back = GameStats.fromJson(jsonDecode(jsonEncode(stats.toJson())));
  check(
    back.of(SudokuDifficulty.easy).averageSeconds == 250,
    'stats round trip average',
  );
  check(
    back.bestStreak == 3 && back.dailyDone.length == 1,
    'stats round trip streak and daily',
  );
  check(
    GameStats.fromJson('garbage').totalPlayed == 0,
    'corrupt stats fall back',
  );

  final settings = const GameSettings(mistakeLimit: 5, soundEnabled: false);
  final sBack = GameSettings.fromJson(
    jsonDecode(jsonEncode(settings.toJson())),
  );
  check(sBack.mistakeLimit == 5 && !sBack.soundEnabled, 'settings round trip');
  check(
    GameSettings.fromJson(<String, Object?>{'mistakeLimit': 7}).mistakeLimit ==
        3,
    'invalid limit sanitized',
  );

  final loud = const GameSettings().copyWith(sfxVolume: 5, musicVolume: -1);
  check(loud.sfxVolume == 1 && loud.musicVolume == 0, 'volumes clamp to 0..1');
  final volBack = GameSettings.fromJson(
    jsonDecode(jsonEncode(const GameSettings(sfxVolume: 0.3, musicVolume: 0.6, musicEnabled: false).toJson())),
  );
  check(volBack.sfxVolume == 0.3 && volBack.musicVolume == 0.6 && !volBack.musicEnabled, 'audio settings round trip');
  check(GameSettings.fromJson(<String, Object?>{'sound': false}).musicVolume == 0.5, 'old saved settings keep defaults for new keys');

  final d = DateTime(2026, 12, 9);
  check(DailyChallenge.keyFor(d) == '20261209', 'daily key');
  final first = SudokuGenerator.generate(
    DailyChallenge.difficultyFor(d),
    seed: DailyChallenge.seedFor(d),
  );
  final second = SudokuGenerator.generate(
    DailyChallenge.difficultyFor(d),
    seed: DailyChallenge.seedFor(d),
  );
  check(
    first.givens.join() == second.givens.join(),
    'daily puzzle deterministic for same date',
  );

  print(
    failures == 0 ? 'MODELS CHECK PASSED' : 'MODELS CHECK FAILED: $failures',
  );
}
