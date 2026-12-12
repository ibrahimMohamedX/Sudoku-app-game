import 'dart:convert';

import 'package:sudoku/core/core.dart';

import '../domain/session/game_state.dart';
import '../domain/settings/game_settings.dart';
import '../domain/stats/game_stats.dart';
import '../domain/stats/journey.dart';
import '../domain/stats/progress.dart';

class SavedGame {
  const SavedGame({required this.state, this.dailyKey});

  final GameState state;
  final String? dailyKey;
}

class GameRepository {
  GameRepository(this._store);

  final KeyValueStore _store;

  static const String _scope = 'sudoku';
  static final String gameKey = StorageKeys.scoped(_scope, 'game');
  static final String settingsKey = StorageKeys.scoped(_scope, 'settings');
  static final String statsKey = StorageKeys.scoped(_scope, 'stats');

  static final String pointsKey = StorageKeys.scoped(_scope, 'points');

  int loadPoints() => int.tryParse(_store.readString(pointsKey) ?? '') ?? 0;

  Future<void> savePoints(int points) async {
    await _store.write(pointsKey, '$points');
  }

  static final String journeyKey = StorageKeys.scoped(_scope, 'journey');

  List<int> loadJourneyStars() {
    final raw = _store.readString(journeyKey) ?? '';
    return List<int>.generate(Journey.stages, (i) {
      final value = i < raw.length ? int.tryParse(raw[i]) ?? 0 : 0;
      return value.clamp(0, 3);
    });
  }

  Future<void> saveJourneyStars(List<int> stars) async {
    await _store.write(journeyKey, stars.join());
  }

  static final String historyKey = StorageKeys.scoped(_scope, 'history');
  static final String badgesKey = StorageKeys.scoped(_scope, 'badges');

  List<GameRecord> loadHistory() {
    final decoded = _decode(_store.readString(historyKey));
    return decoded is List
        ? decoded.map(GameRecord.fromJson).whereType<GameRecord>().toList()
        : <GameRecord>[];
  }

  Future<void> saveHistory(List<GameRecord> history) async {
    await _store.write(historyKey, jsonEncode(history));
  }

  Set<String> loadBadges() =>
      (_store.readString(badgesKey) ?? '').split(',').toSet()..remove('');

  Future<void> saveBadges(Set<String> badges) async {
    await _store.write(badgesKey, badges.join(','));
  }

  SavedGame? loadGame() {
    final decoded = _decode(_store.readString(gameKey));
    if (decoded is! Map) {
      return null;
    }
    final state = GameState.fromJson(decoded['state']);
    if (state == null || state.isFinished) {
      return null;
    }
    final daily = decoded['daily'];
    return SavedGame(state: state, dailyKey: daily is String ? daily : null);
  }

  Future<void> saveGame(GameState state, {String? dailyKey}) async {
    final payload = jsonEncode(<String, Object?>{
      'state': state.toJson(),
      'daily': dailyKey,
    });
    await _store.write(gameKey, payload);
  }

  Future<void> clearGame() async {
    await _store.remove(gameKey);
  }

  GameSettings loadSettings() {
    return GameSettings.fromJson(_decode(_store.readString(settingsKey)));
  }

  Future<void> saveSettings(GameSettings settings) async {
    await _store.write(settingsKey, jsonEncode(settings.toJson()));
  }

  GameStats loadStats() {
    return GameStats.fromJson(_decode(_store.readString(statsKey)));
  }

  Future<void> saveStats(GameStats stats) async {
    await _store.write(statsKey, jsonEncode(stats.toJson()));
  }

  Object? _decode(String? raw) {
    if (raw == null || raw.isEmpty) {
      return null;
    }
    try {
      return jsonDecode(raw);
    } on FormatException {
      return null;
    }
  }
}
