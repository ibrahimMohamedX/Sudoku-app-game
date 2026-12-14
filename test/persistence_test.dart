import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sudoku/features/game/data/game_repository.dart';
import 'package:sudoku/features/game/domain/engine/sudoku_difficulty.dart';
import 'package:sudoku/features/game/presentation/controller/game_controller.dart';
import 'package:sudoku/features/game/presentation/feedback/game_feedback.dart';
import 'package:sudoku/features/game/presentation/widgets/sudoku_board.dart';

import 'support/memory_store.dart';

GameController _controller(MemoryStore store) {
  return GameController(
    repository: GameRepository(store),
    feedback: const SilentGameFeedback(),
  );
}

Widget _app(GameController controller) {
  return MaterialApp(
    home: Scaffold(
      body: ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          return SudokuBoard(controller: controller, size: 360);
        },
      ),
    ),
  );
}

void main() {
  testWidgets('moving the selection does not rewrite the saved game', (
    tester,
  ) async {
    final store = MemoryStore();
    final controller = _controller(store);
    await tester.runAsync(
      () => controller.startNew(SudokuDifficulty.easy, seed: 8),
    );
    await tester.pumpWidget(_app(controller));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 80)),
    );
    final saved = store.writes;

    for (var cell = 0; cell < 10; cell++) {
      controller.select(cell);
      await tester.pump();
    }
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 80)),
    );
    expect(
      store.writes,
      saved,
      reason: 'a selection is not progress and must not write the game',
    );

    final state = controller.state!;
    final cell = state.puzzle.givens.indexWhere((value) => value == 0);
    controller.select(cell);
    controller.input(state.puzzle.solution[cell]);
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 80)),
    );
    expect(
      store.writes,
      greaterThan(saved),
      reason: 'a real move still saves',
    );

    await tester.pumpWidget(const SizedBox.shrink());
    controller.dispose();
  });
}
