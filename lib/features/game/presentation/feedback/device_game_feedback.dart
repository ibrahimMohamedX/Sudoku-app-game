import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';
import 'package:sudoku/core/core.dart';

import '../../domain/settings/game_settings.dart';
import 'game_feedback.dart';

class DeviceGameFeedback implements GameFeedback {
  DeviceGameFeedback({required this.settings});

  static const String _musicAsset = 'music/ambient_loop.mp3';
  static const double _musicGain = 0.7;
  static const int _minGapMs = 35;

  final GameSettings Function() settings;
  final Map<GameSound, AudioPlayer> _players = <GameSound, AudioPlayer>{};
  final Map<GameSound, int> _lastPlayed = <GameSound, int>{};
  final Stopwatch _clock = Stopwatch()..start();
  Future<void> _musicQueue = Future<void>.value();
  AudioPlayer? _music;
  bool _musicPlaying = false;
  double _musicVolume = -1;
  bool _appActive = true;
  bool _disposed = false;

  @override
  void sound(GameSound sound) {
    final current = settings();
    if (_disposed || !current.soundEnabled || current.sfxVolume <= 0) {
      return;
    }
    final now = _clock.elapsedMilliseconds;
    final last = _lastPlayed[sound];
    if (last != null && now - last < _minGapMs) {
      return;
    }
    _lastPlayed[sound] = now;
    unawaited(_play(sound, current.sfxVolume));
  }

  @override
  void tone(int digit) => sound(GameSound.toneFor(digit));

  @override
  void haptic(GameHaptic haptic) {
    if (_disposed || !settings().hapticsEnabled) {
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
  void setAppActive(bool active) {
    if (_appActive == active) {
      return;
    }
    _appActive = active;
    syncMusic();
  }

  @override
  void syncMusic() {
    if (_disposed) {
      return;
    }
    _musicQueue = _musicQueue.then((_) => _applyMusic()).catchError((
      Object error,
      StackTrace stackTrace,
    ) {
      AppLogger.error(
        'Music update failed',
        error: error,
        stackTrace: stackTrace,
        tag: 'sound',
      );
    });
  }

  Future<void> _applyMusic() async {
    if (_disposed) {
      return;
    }
    final current = settings();
    final enabled = current.musicEnabled && current.musicVolume > 0;
    final volume = current.musicVolume * _musicGain;
    if (!enabled) {
      await _releaseMusic();
      return;
    }
    if (!_appActive) {
      final player = _music;
      if (player != null && _musicPlaying) {
        await player.pause();
        _musicPlaying = false;
      }
      return;
    }
    var player = _music;
    if (player == null) {
      player = AudioPlayer();
      _music = player;
      try {
        await player.setReleaseMode(ReleaseMode.loop);
        await player.play(AssetSource(_musicAsset), volume: volume);
      } catch (_) {
        _music = null;
        await player.dispose();
        rethrow;
      }
      _musicPlaying = true;
      _musicVolume = volume;
      return;
    }
    if (_musicPlaying && (volume - _musicVolume).abs() < 0.001) {
      return;
    }
    await player.setVolume(volume);
    _musicVolume = volume;
    if (!_musicPlaying) {
      await player.resume();
      _musicPlaying = true;
    }
  }

  Future<void> _releaseMusic() async {
    final player = _music;
    _music = null;
    _musicPlaying = false;
    _musicVolume = -1;
    if (player != null) {
      await player.stop();
      await player.dispose();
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
    try {
      await _releaseMusic();
    } catch (error, stackTrace) {
      AppLogger.error(
        'Music dispose failed',
        error: error,
        stackTrace: stackTrace,
        tag: 'sound',
      );
    }
  }

  Future<void> _play(GameSound sound, double volume) async {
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
        volume: (volume * _gain(sound)).clamp(0.0, 1.0),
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

  double _gain(GameSound sound) {
    return switch (sound) {
      GameSound.tap || GameSound.pencil || GameSound.erase => 0.55,
      GameSound.win || GameSound.lose => 0.95,
      _ => 0.8,
    };
  }
}
