enum GameEventType {
  select,
  place,
  noteToggle,
  erase,
  mistake,
  correct,
  unitComplete,
  digitComplete,
  undo,
  redo,
  hint,
  hintReveal,
  autoNotes,
  won,
  lost,
}

class GameEvent {
  const GameEvent(
    this.type, {
    this.cell = -1,
    this.digit = 0,
    this.units = const <int>[],
  });

  final GameEventType type;
  final int cell;
  final int digit;
  final List<int> units;
}
