import 'package:sudoku/core/core.dart';

/// How the player asked to be taught. Stored once on the first launch and
/// changeable from Settings.
enum PlayMode {
  /// No coaching: the app gets out of the way.
  free,

  /// The app teaches: the intro runs and the board offers a nudge.
  guided,

  /// Everything stays available, nothing is pushed.
  both;

  String get labelKey => switch (this) {
    PlayMode.free => 'sudoku.play.free',
    PlayMode.guided => 'sudoku.play.guided',
    PlayMode.both => 'sudoku.play.both',
  };

  String get bodyKey => switch (this) {
    PlayMode.free => 'sudoku.play.free.body',
    PlayMode.guided => 'sudoku.play.guided.body',
    PlayMode.both => 'sudoku.play.both.body',
  };

  bool get teaches => this == PlayMode.guided;
  bool get showsIntro => this != PlayMode.free;
}

class PlayModeStore {
  PlayModeStore([KeyValueStore? store])
    : _store = store ?? DevCore.locator<KeyValueStore>();

  final KeyValueStore _store;

  static final String key = StorageKeys.scoped('sudoku', 'play_mode');

  PlayMode? get chosen {
    final raw = _store.readString(key);
    for (final mode in PlayMode.values) {
      if (mode.name == raw) {
        return mode;
      }
    }
    return null;
  }

  bool get hasChosen => chosen != null;

  PlayMode get mode => chosen ?? PlayMode.both;

  Future<void> save(PlayMode mode) => _store.write(key, mode.name);
}
