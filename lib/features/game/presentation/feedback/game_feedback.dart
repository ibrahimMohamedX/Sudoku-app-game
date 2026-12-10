import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';
import 'package:sudoku/core/core.dart';

enum GameSound {
  tap,
  place,
  correct,
  error,
  erase,
  undo,
  note,
  hint,
  complete,
  win,
  lose,
}

enum GameHaptic { selection, light, medium, heavy, error }

abstract interface class GameFeedback {
  void sound(GameSound sound);

  void haptic(GameHaptic haptic);

  Future<void> dispose();
}

class SilentGameFeedback implements GameFeedback {
  const SilentGameFeedback();

  @override
  void sound(GameSound sound) {}

  @override
  void haptic(GameHaptic haptic) {}

  @override
  Future<void> dispose() async {}
}

class DeviceGameFeedback implements GameFeedback {
  DeviceGameFeedback({
    required this.soundEnabled,
    required this.hapticsEnabled,
  });

  final bool Function() soundEnabled;
  final bool Function() hapticsEnabled;
  final Map<GameSound, AudioPlayer> _players = <GameSound, AudioPlayer>{};
  bool _disposed = false;

  @override
  void sound(GameSound sound) {
    if (_disposed || !soundEnabled()) {
      return;
    }
    unawaited(_play(sound));
  }

  @override
  void haptic(GameHaptic haptic) {
    if (_disposed || !hapticsEnabled()) {
      return;
    }
    switch (haptic) {
      case GameHaptic.selection:
        unawaited(HapticFeedback.selectionClick());
      case GameHaptic.light:
        unawaited(HapticFeedback.lightImpact());
      case GameHaptic.medium:
        unawaited(HapticFeedback.mediumImpact());
      case GameHaptic.heavy:
        unawaited(HapticFeedback.heavyImpact());
      case GameHaptic.error:
        unawaited(HapticFeedback.heavyImpact());
        unawaited(
          Future<void>.delayed(
            const Duration(milliseconds: 90),
            HapticFeedback.heavyImpact,
          ),
        );
    }
  }

  @override
  Future<void> dispose() async {
    _disposed = true;
    final players = _players.values.toList();
    _players.clear();
    for (final player in players) {
      try {
        await player.dispose();
      } catch (error, stackTrace) {
        AppLogger.error(
          'Audio dispose failed',
          error: error,
          stackTrace: stackTrace,
          tag: 'sound',
        );
      }
    }
  }

  Future<void> _play(GameSound sound) async {
    try {
      var player = _players[sound];
      if (player == null) {
        player = AudioPlayer();
        _players[sound] = player;
        await player.setReleaseMode(ReleaseMode.stop);
        await player.setPlayerMode(PlayerMode.lowLatency);
      }
      await player.stop();
      await player.play(
        AssetSource('sounds/${sound.name}.wav'),
        volume: _volume(sound),
      );
    } catch (error, stackTrace) {
      AppLogger.error(
        'Sound ${sound.name} failed',
        error: error,
        stackTrace: stackTrace,
        tag: 'sound',
      );
    }
  }

  double _volume(GameSound sound) {
    return switch (sound) {
      GameSound.tap || GameSound.note || GameSound.erase => 0.5,
      GameSound.win || GameSound.lose => 0.9,
      _ => 0.75,
    };
  }
}
