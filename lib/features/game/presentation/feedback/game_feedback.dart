enum GameSound {
  tap,
  pencil,
  erase,
  undo,
  redo,
  error,
  hint,
  unit,
  digit,
  win,
  lose,
  tone1,
  tone2,
  tone3,
  tone4,
  tone5,
  tone6,
  tone7,
  tone8,
  tone9;

  static GameSound toneFor(int digit) {
    final index = digit.clamp(1, 9) - 1;
    return GameSound.values[GameSound.tone1.index + index];
  }
}

enum GameHaptic { selection, light, medium, heavy, error }

abstract interface class GameFeedback {
  void sound(GameSound sound);

  void tone(int digit);

  void haptic(GameHaptic haptic);

  void syncMusic();

  void setAppActive(bool active);

  Future<void> dispose();
}

class SilentGameFeedback implements GameFeedback {
  const SilentGameFeedback();

  @override
  void sound(GameSound sound) {}

  @override
  void tone(int digit) {}

  @override
  void haptic(GameHaptic haptic) {}

  @override
  void syncMusic() {}

  @override
  void setAppActive(bool active) {}

  @override
  Future<void> dispose() async {}
}
