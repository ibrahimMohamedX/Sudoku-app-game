import 'dart:convert';

import 'package:sudoku/core/core.dart';

import '../domain/session/game_state.dart';
import '../domain/settings/game_settings.dart';
import '../domain/stats/game_stats.dart';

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
