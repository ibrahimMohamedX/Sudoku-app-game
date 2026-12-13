import '../session/game_state.dart';

abstract final class PointsRules {
  static const int reviveCost = 120;

  static int reward(GameState state) {
    final base = (state.puzzle.difficulty.index + 1) * 40;
    final total =
        base +
        (state.mistakes == 0 ? 20 : 0) +
        (state.hintsUsed == 0 ? 20 : 0);
    return state.revived ? total ~/ 2 : total;
  }
}
