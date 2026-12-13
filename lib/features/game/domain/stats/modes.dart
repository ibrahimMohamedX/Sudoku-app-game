enum GameMode { timeAttack, noMistakes, survival }

abstract final class Modes {
  static const int timeLimit = 480;

  static String key(GameMode mode) => 'mode:${mode.name}';

  static GameMode? of(String? value) {
    for (final mode in GameMode.values) {
      if (key(mode) == value) {
        return mode;
      }
    }
    return null;
  }
}
