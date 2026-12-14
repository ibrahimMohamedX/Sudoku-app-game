import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sudoku/features/game/data/game_repository.dart';
import 'package:sudoku/features/game/domain/engine/sudoku_difficulty.dart';
import 'package:sudoku/features/game/presentation/controller/game_controller.dart';
import 'package:sudoku/features/game/presentation/feedback/game_feedback.dart';
import 'package:sudoku/features/game/presentation/widgets/sudoku_board.dart';

import 'support/memory_store.dart';

const double _boardSize = 360;
const double _cell = _boardSize / 9;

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
          return SudokuBoard(controller: controller, size: _boardSize);
        },
      ),
    ),
  );
}

void main() {
  testWidgets('a tap paints the new highlight at once, with nothing animating', (
    tester,
  ) async {
    final controller = _controller(MemoryStore());
    await tester.runAsync(
      () => controller.startNew(SudokuDifficulty.easy, seed: 8),
    );
    await tester.pumpWidget(_app(controller));
    final origin = tester.getTopLeft(find.byType(SudokuBoard));

    // First selection, then a second cell that shares no row, column or box.
    await tester.tapAt(origin + const Offset(_cell / 2, _cell / 2));
    await tester.pump();
    expect(controller.state!.selected, 0);
    await tester.pump(const Duration(milliseconds: 400));

    await tester.tapAt(
      origin + const Offset(4 * _cell + _cell / 2, 4 * _cell + _cell / 2),
    );
    await tester.pump();
    expect(controller.state!.selected, 40);

    // The bug: every cell cross-faded its fill for 160ms and the selection
    // ring slid across the board for 170ms, so one tap left ~20 animations
    // running and the previous selection's cells lit for a few frames.
    expect(
      tester.binding.transientCallbackCount,
      0,
      reason: 'a selection change must not leave animations running',
    );

    await tester.pumpWidget(const SizedBox.shrink());
    controller.dispose();
  });
}
