import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:sudoku/features/game/data/game_repository.dart';
import 'package:sudoku/features/game/domain/engine/sudoku_difficulty.dart';
import 'package:sudoku/features/game/domain/engine/sudoku_generator.dart';
import 'package:sudoku/features/game/domain/session/game_session.dart';
import 'package:sudoku/features/game/domain/settings/daily_challenge.dart';
import 'package:sudoku/features/game/domain/settings/game_settings.dart';
import 'package:sudoku/features/game/domain/stats/game_stats.dart';

import 'support/memory_store.dart';

void main() {
  test('stats track best time, streaks and daily completion', () {
    var stats = const GameStats().recordResult(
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
    expect(stats.of(SudokuDifficulty.easy).bestSeconds, 300);
    expect(stats.currentStreak, 2);
    expect(stats.isDailyDone('20261209'), isTrue);
    stats = stats.recordResult(
      difficulty: SudokuDifficulty.hard,
      won: false,
      seconds: 10,
      hintsUsed: 0,
    );
    expect(stats.currentStreak, 0);
    expect(stats.bestStreak, 2);
    final back = GameStats.fromJson(jsonDecode(jsonEncode(stats.toJson())));
    expect(back.totalPlayed, 3);
  });

  test('settings sanitize invalid values', () {
    expect(
      GameSettings.fromJson(<String, Object?>{'mistakeLimit': 7}).mistakeLimit,
      3,
    );
    expect(GameSettings.fromJson('x').soundEnabled, isTrue);
  });

  test('daily challenge is deterministic per date', () {
    final date = DateTime(2026, 12, 9);
    final a = SudokuGenerator.generate(
      DailyChallenge.difficultyFor(date),
      seed: DailyChallenge.seedFor(date),
    );
    final b = SudokuGenerator.generate(
      DailyChallenge.difficultyFor(date),
      seed: DailyChallenge.seedFor(date),
    );
    expect(a.givens, b.givens);
  });

  test('repository persists and clears games, settings and stats', () async {
    final repository = GameRepository(MemoryStore());
    final puzzle = SudokuGenerator.generate(SudokuDifficulty.easy, seed: 3);
    final session = GameSession.start(puzzle);
    await repository.saveGame(session.state, dailyKey: '20261209');
    final saved = repository.loadGame();
    expect(saved, isNotNull);
    expect(saved!.dailyKey, '20261209');
    expect(saved.state.values, session.state.values);
    await repository.clearGame();
    expect(repository.loadGame(), isNull);
    await repository.saveSettings(const GameSettings(mistakeLimit: 5));
    expect(repository.loadSettings().mistakeLimit, 5);
    await repository.saveStats(
      const GameStats().recordResult(
        difficulty: SudokuDifficulty.easy,
        won: true,
        seconds: 99,
        hintsUsed: 0,
      ),
    );
    expect(repository.loadStats().totalWon, 1);
  });

  test('repository ignores corrupt payloads', () async {
    final store = MemoryStore();
    await store.write(GameRepository.gameKey, '{not json');
    await store.write(GameRepository.statsKey, '[]');
    final repository = GameRepository(store);
    expect(repository.loadGame(), isNull);
    expect(repository.loadStats().totalPlayed, 0);
  });
}
