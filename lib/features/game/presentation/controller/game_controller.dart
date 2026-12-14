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
import '../../domain/stats/journey.dart';
import '../../domain/stats/modes.dart';
import '../../domain/stats/points_rules.dart';
import '../../domain/stats/progress.dart';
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

  /// Journey levels are played on fixed terms: no settings button while one
  /// is on the board, and the mistake limit below never comes from settings.
  static const int _journeyMistakes = 3;

  /// True while the board on screen belongs to a journey stage.
  bool get isJourneyLevel => Journey.stageOf(_dailyKey) != null;

  late final List<int> journeyStars = _repository.loadJourneyStars();

  Future<bool> startJourney(int stage) async {
    if (_generating) {
      return false;
    }
    return _generate(
      Journey.difficultyOf(stage),
      Journey.seedOf(stage),
      Journey.key(stage),
    );
  }

  int _survivalHearts = 3;

  Future<bool> startMode(
    GameMode mode, {
    SudokuDifficulty? difficulty,
    int hearts = 3,
  }) async {
    if (_generating) {
      return false;
    }
    _survivalHearts = hearts;
    return _generate(
      difficulty ??
          (mode == GameMode.survival
              ? SudokuDifficulty.easy
              : SudokuDifficulty.medium),
      null,
      Modes.key(mode),
    );
  }

  Future<bool> replay() async {
    final mode = Modes.of(_dailyKey);
    final last = state;
    if (mode == GameMode.survival &&
        last != null &&
        last.status == GameStatus.won) {
      final next = last.puzzle.difficulty.index + 1;
      return startMode(
        GameMode.survival,
        difficulty: SudokuDifficulty.values[next.clamp(0, 3)],
        hearts: last.maxMistakes - last.mistakes,
      );
    }
    if (mode != null) {
      return startMode(mode);
    }
    final stage = Journey.stageOf(_dailyKey);
    if (stage != null) {
      return startJourney(stage);
    }
    final difficulty = state?.puzzle.difficulty;
    return difficulty != null && await startNew(difficulty);
  }

  late final List<GameRecord> history = _repository.loadHistory();
  late final Set<String> unlocked = _repository.loadBadges();

  void _saveHistory() {
    final snapshot = List<GameRecord>.of(history);
    _enqueue(() => _repository.saveHistory(snapshot));
  }

  void _record(GameState finished) {
    history.add(
      GameRecord(
        won: finished.status == GameStatus.won,
        seconds: finished.seconds,
        mistakes: finished.mistakes,
        hints: finished.hintsUsed,
      ),
    );
    if (history.length > 200) {
      history.removeAt(0);
    }
    _saveHistory();
    final fresh = Progress.achievements(_stats, history, journeyStars).entries
        .where((e) => e.value && !unlocked.contains(e.key))
        .map((e) => e.key)
        .toList();
    if (fresh.isEmpty) {
      return;
    }
    unlocked.addAll(fresh);
    final badges = Set<String>.of(unlocked);
    _enqueue(() => _repository.saveBadges(badges));
    _setPoints(points + fresh.length * Progress.achievementReward);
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
      final journeyStage = Journey.stageOf(dailyKey);
      final int maxMistakes;
      if (journeyStage != null) {
        // A journey level never reads the mistake-limit setting: the stage
        // decides, so every stage of the journey plays on the same terms.
        maxMistakes = Journey.isChallenge(journeyStage)
            ? 1
            : _journeyMistakes;
      } else {
        maxMistakes = switch (Modes.of(dailyKey)) {
          GameMode.noMistakes => 1,
          GameMode.survival => _survivalHearts,
          _ => _settings.mistakeLimit,
        };
      }
      _session = GameSession.start(puzzle, maxMistakes: maxMistakes);
      seconds.value = Modes.of(dailyKey) == GameMode.timeAttack
          ? Modes.timeLimit
          : 0;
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
    final after = session.state;
    if (events.isEmpty && identical(before, after)) {
      return;
    }
    for (final event in events) {
      if (!_events.isClosed) {
        _events.add(event);
      }
    }
    _playFeedback(events);
    _feedback.syncMusic();
    if (after.isFinished) {
      _finish(after);
    } else if (_boardMoved(before, after)) {
      // Moving the selection is not progress: saving on every tap meant a full
      // game write for a tap that changed nothing but the cursor. A real move,
      // a note, a mistake or a hint still saves, and so does the timer.
      _save();
    }
    _notify();
  }

  bool _boardMoved(GameState before, GameState after) {
    return !identical(before.values, after.values) ||
        !identical(before.notes, after.notes) ||
        before.mistakes != after.mistakes ||
        before.hintsUsed != after.hintsUsed ||
        before.status != after.status;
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

  GameStats? _statsBeforeLoss;

  int get points => _cachedPoints ?? _repository.loadPoints();

  bool get canRevive =>
      _session?.state.status == GameStatus.lost &&
      !_session!.state.revived &&
      Modes.of(_dailyKey) != GameMode.timeAttack &&
      _statsBeforeLoss != null &&
      points >= PointsRules.reviveCost;

  bool revive() {
    if (!canRevive || !_session!.revive()) {
      return false;
    }
    _setPoints(points - PointsRules.reviveCost);
    final previous = _statsBeforeLoss!;
    _stats = previous;
    _statsBeforeLoss = null;
    if (history.isNotEmpty) {
      history.removeLast();
      _saveHistory();
    }
    _recorded = false;
    _result = null;
    _enqueue(() => _repository.saveStats(previous));
    _save();
    _startTimer();
    _feedback.syncMusic();
    _notify();
    return true;
  }

  int? _cachedPoints;

  void _setPoints(int value) {
    _cachedPoints = value;
    _enqueue(() => _repository.savePoints(value));
  }

  int _rate(GameState finished) {
    final stars = Journey.stars(
      mistakes: finished.mistakes,
      hints: finished.hintsUsed,
      revived: finished.revived,
    );
    final par = (finished.puzzle.difficulty.index + 1) * 360;
    return stars == 3 && finished.seconds > par ? 2 : stars;
  }

  void _finish(GameState finished) {
    _stopTimer();
    if (_recorded) {
      return;
    }
    _recorded = true;
    final won = finished.status == GameStatus.won;
    final previousBest = _stats.of(finished.puzzle.difficulty).bestSeconds;
    final repeatedDaily =
        _dailyKey != null && _stats.dailyDone.contains(_dailyKey);
    final stage = Journey.stageOf(_dailyKey);
    var earned = won && !repeatedDaily ? PointsRules.reward(finished) : 0;
    if (won && stage != null) {
      final previous = journeyStars[stage];
      final stars = Journey.stars(
        mistakes: finished.mistakes,
        hints: finished.hintsUsed,
        revived: finished.revived,
      );
      if (previous > 0) {
        earned = 0;
      } else if (stage % Journey.zoneSize == Journey.zoneSize - 1) {
        earned += 100;
      }
      if (stars > previous) {
        journeyStars[stage] = stars;
        final snapshotStars = List<int>.of(journeyStars);
        _enqueue(() => _repository.saveJourneyStars(snapshotStars));
      }
    }
    _statsBeforeLoss = won ? null : _stats;
    if (earned > 0) {
      _setPoints(points + earned);
    }
    _stats = _stats.recordResult(
      difficulty: finished.puzzle.difficulty,
      won: won,
      seconds: finished.seconds,
      hintsUsed: finished.hintsUsed,
      dailyKey: stage == null && Modes.of(_dailyKey) == null
          ? _dailyKey
          : null,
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
      pointsEarned: earned,
      rating: won ? _rate(finished) : 0,
    );
    _record(finished);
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
      final timed = Modes.of(_dailyKey) == GameMode.timeAttack;
      seconds.value = timed
          ? Modes.timeLimit - session.state.seconds
          : session.state.seconds;
      if (timed && session.state.seconds >= Modes.timeLimit) {
        session.timeUp();
        _finish(session.state);
        _notify();
        return;
      }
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
