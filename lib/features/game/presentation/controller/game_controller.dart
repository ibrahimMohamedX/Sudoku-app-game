import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:sudoku/core/core.dart';

import '../../data/game_repository.dart';
import '../../domain/engine/sudoku_difficulty.dart';
import '../../domain/engine/sudoku_generator.dart';
import '../../domain/engine/sudoku_puzzle.dart';
import '../../domain/session/game_event.dart';
import '../../domain/session/game_session.dart';
import '../../domain/session/game_state.dart';
import '../../domain/settings/daily_challenge.dart';
import '../../domain/settings/game_settings.dart';
import '../../domain/stats/game_stats.dart';
import '../feedback/game_feedback.dart';
import 'game_result.dart';

Map<String, Object?> _generateInIsolate(Map<String, Object?> request) {
  final difficulty = SudokuDifficulty.values[request['difficulty']! as int];
  final puzzle = SudokuGenerator.generate(
    difficulty,
    seed: request['seed'] as int?,
  );
  return puzzle.toJson();
}

class GameController extends ChangeNotifier {
  GameController({
    required GameRepository repository,
    required GameFeedback feedback,
  }) : _repository = repository,
       _feedback = feedback;

  final GameRepository _repository;
  final GameFeedback _feedback;
  final ValueNotifier<int> seconds = ValueNotifier<int>(0);
  final StreamController<GameEvent> _events =
      StreamController<GameEvent>.broadcast();

  GameSettings _settings = const GameSettings();
  GameStats _stats = const GameStats();
  GameSession? _session;
  GameResult? _result;
  Timer? _timer;
  AppLifecycleListener? _lifecycle;
  Future<void> _queue = Future<void>.value();
  bool _recorded = false;
  String? _dailyKey;
  bool _generating = false;
  bool _disposed = false;

  GameSettings get settings => _settings;

  GameStats get stats => _stats;

  GameState? get state => _session?.state;

  GameResult? get result => _result;

  bool get isGenerating => _generating;

  bool get hasSavedGame {
    final current = _session?.state;
    return current != null && !current.isFinished;
  }

  String? get dailyKey => _dailyKey;

  Stream<GameEvent> get events => _events.stream;

  bool get isTodayDone =>
      _stats.isDailyDone(DailyChallenge.keyFor(DateTime.now()));

  GameFeedback get feedback => _feedback;

  Future<void> load() async {
    _settings = _repository.loadSettings();
    _stats = _repository.loadStats();
    _lifecycle ??= AppLifecycleListener(
      onStateChange: (state) {
        _feedback.setAppActive(state == AppLifecycleState.resumed);
      },
    );
    _feedback.syncMusic();
    final saved = _repository.loadGame();
    if (saved != null) {
      _session = GameSession(saved.state);
      _dailyKey = saved.dailyKey;
      seconds.value = saved.state.seconds;
    }
    _notify();
  }

  Future<bool> startNew(SudokuDifficulty difficulty, {int? seed}) async {
    if (_generating) {
      return false;
    }
    return _generate(difficulty, seed, null);
  }

  Future<bool> startDaily() async {
    if (_generating) {
      return false;
    }
    final today = DateTime.now();
    return _generate(
      DailyChallenge.difficultyFor(today),
      DailyChallenge.seedFor(today),
      DailyChallenge.keyFor(today),
    );
  }

  Future<bool> _generate(
    SudokuDifficulty difficulty,
    int? seed,
    String? dailyKey,
  ) async {
    _generating = true;
    _notify();
    var started = false;
    try {
      final json = await compute(_generateInIsolate, <String, Object?>{
        'difficulty': difficulty.index,
        'seed': seed,
      });
      final puzzle = SudokuPuzzle.fromJson(json);
      if (puzzle == null || _disposed) {
        return false;
      }
      _result = null;
      _recorded = false;
      _dailyKey = dailyKey;
      _session = GameSession.start(puzzle, maxMistakes: _settings.mistakeLimit);
      seconds.value = 0;
      _startTimer();
      _save();
      _feedback.syncMusic();
      started = true;
    } catch (error, stackTrace) {
      AppLogger.error(
        'Puzzle generation failed',
        error: error,
        stackTrace: stackTrace,
        tag: 'game',
      );
    } finally {
      _generating = false;
      _notify();
    }
    return started;
  }

  void resume() {
    final session = _session;
    if (session == null || session.state.isFinished) {
      return;
    }
    session.resume();
    _startTimer();
    _notify();
  }

  void pause() {
    final session = _session;
    if (session == null || !session.state.isPlaying) {
      return;
    }
    session.pause();
    _stopTimer();
    _save();
    _notify();
  }

  void togglePause() {
    final current = _session?.state;
    if (current == null) {
      return;
    }
    if (current.status == GameStatus.paused) {
      resume();
    } else {
      pause();
    }
  }

  void select(int cell) => _run((session) => session.select(cell));

  void moveSelection(int rowDelta, int colDelta) {
    _run((session) => session.moveSelection(rowDelta, colDelta));
  }

  void input(int digit) => _run((session) => session.input(digit));

  void erase() => _run((session) => session.erase());

  void undo() => _run((session) => session.undo());

  void redo() => _run((session) => session.redo());

  void hint() => _run((session) => session.requestHint());

  void dismissHint() => _run((session) => session.dismissHint());

  void fillNotes() => _run((session) => session.fillNotes());

  void toggleNotes() => _run((session) => session.toggleNotesMode());

  Future<void> updateSettings(
    GameSettings settings, {
    bool persist = true,
  }) async {
    _settings = settings;
    _feedback.syncMusic();
    _notify();
    if (persist) {
      _enqueue(() => _repository.saveSettings(settings));
    }
  }

  Future<void> leaveGame() async {
    final session = _session;
    if (session == null) {
      return;
    }
    if (session.state.isFinished) {
      _session = null;
      _result = null;
      _notify();
      return;
    }
    session.pause();
    _stopTimer();
    _save();
    _notify();
  }

  Future<void> abandonGame() async {
    _stopTimer();
    _session = null;
    _result = null;
    _dailyKey = null;
    _enqueue(_repository.clearGame);
    _notify();
  }

  void _run(List<GameEvent> Function(GameSession session) action) {
    final session = _session;
    if (session == null) {
      return;
    }
    final before = session.state;
    final events = action(session);
    if (events.isEmpty && identical(before, session.state)) {
      return;
    }
    for (final event in events) {
      if (!_events.isClosed) {
        _events.add(event);
      }
    }
    _playFeedback(events);
    _feedback.syncMusic();
    if (session.state.isFinished) {
      _finish(session.state);
    } else {
      _save();
    }
    _notify();
  }

  void _playFeedback(List<GameEvent> events) {
    bool has(GameEventType type) => events.any((event) => event.type == type);
    final digitDone = has(GameEventType.digitComplete);
    if (has(GameEventType.won)) {
      _feedback.sound(GameSound.win);
      _feedback.haptic(GameHaptic.heavy);
    } else if (has(GameEventType.lost)) {
      _feedback.sound(GameSound.lose);
      _feedback.haptic(GameHaptic.error);
    } else if (has(GameEventType.unitComplete)) {
      _feedback.sound(GameSound.unit);
      _feedback.haptic(GameHaptic.medium);
    } else if (digitDone) {
      _feedback.sound(GameSound.digit);
      _feedback.haptic(GameHaptic.medium);
    } else if (has(GameEventType.mistake)) {
      _feedback.sound(GameSound.error);
      _feedback.haptic(GameHaptic.error);
    } else if (has(GameEventType.correct)) {
      final correct = events.firstWhere(
        (event) => event.type == GameEventType.correct,
      );
      _feedback.tone(correct.digit);
      _feedback.haptic(GameHaptic.light);
    } else if (has(GameEventType.hint)) {
      _feedback.sound(GameSound.hint);
      _feedback.haptic(GameHaptic.selection);
    } else if (has(GameEventType.erase)) {
      _feedback.sound(GameSound.erase);
      _feedback.haptic(GameHaptic.selection);
    } else if (has(GameEventType.undo)) {
      _feedback.sound(GameSound.undo);
      _feedback.haptic(GameHaptic.selection);
    } else if (has(GameEventType.redo)) {
      _feedback.sound(GameSound.redo);
      _feedback.haptic(GameHaptic.selection);
    } else if (has(GameEventType.noteToggle) || has(GameEventType.autoNotes)) {
      _feedback.sound(GameSound.pencil);
      _feedback.haptic(GameHaptic.selection);
    } else if (has(GameEventType.select)) {
      _feedback.sound(GameSound.tap);
      _feedback.haptic(GameHaptic.selection);
    }
  }

  void _finish(GameState finished) {
    _stopTimer();
    if (_recorded) {
      return;
    }
    _recorded = true;
    final won = finished.status == GameStatus.won;
    final previousBest = _stats.of(finished.puzzle.difficulty).bestSeconds;
    _stats = _stats.recordResult(
      difficulty: finished.puzzle.difficulty,
      won: won,
      seconds: finished.seconds,
      hintsUsed: finished.hintsUsed,
      dailyKey: _dailyKey,
    );
    _result = GameResult(
      won: won,
      difficulty: finished.puzzle.difficulty,
      seconds: finished.seconds,
      mistakes: finished.mistakes,
      hintsUsed: finished.hintsUsed,
      isNewBest:
          won &&
          finished.hintsUsed == 0 &&
          (previousBest == null || finished.seconds < previousBest),
      streak: _stats.currentStreak,
    );
    final snapshot = _stats;
    _enqueue(() => _repository.saveStats(snapshot));
    _enqueue(_repository.clearGame);
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      final session = _session;
      if (session == null || !session.state.isPlaying) {
        return;
      }
      session.tick();
      seconds.value = session.state.seconds;
      if (session.state.seconds % 5 == 0) {
        _save();
      }
    });
  }

  void _stopTimer() {
    _timer?.cancel();
    _timer = null;
  }

  void _save() {
    final session = _session;
    if (session == null || session.state.isFinished) {
      return;
    }
    final snapshot = session.state;
    final key = _dailyKey;
    _enqueue(() => _repository.saveGame(snapshot, dailyKey: key));
  }

  void _enqueue(Future<void> Function() job) {
    _queue = _queue.then((_) => job()).catchError((
      Object error,
      StackTrace stackTrace,
    ) {
      AppLogger.error(
        'Persistence failed',
        error: error,
        stackTrace: stackTrace,
        tag: 'game',
      );
    });
  }

  void _notify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _lifecycle?.dispose();
    _stopTimer();
    unawaited(_events.close());
    seconds.dispose();
    unawaited(_feedback.dispose());
    super.dispose();
  }
}
