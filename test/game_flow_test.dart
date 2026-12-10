import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sudoku/features/game/data/game_repository.dart';
import 'package:sudoku/features/game/domain/engine/sudoku_difficulty.dart';
import 'package:sudoku/features/game/domain/session/game_state.dart';
import 'package:sudoku/features/game/presentation/controller/game_controller.dart';
import 'package:sudoku/features/game/presentation/feedback/game_feedback.dart';
import 'package:sudoku/features/game/presentation/widgets/number_pad.dart';
import 'package:sudoku/features/game/presentation/widgets/sudoku_board.dart';
import 'package:sudoku/shared/theme/sudoku_palette.dart';

import 'support/memory_store.dart';

GameController _controller(MemoryStore store) {
  return GameController(
    repository: GameRepository(store),
    feedback: const SilentGameFeedback(),
  );
}

void main() {
  testWidgets('controller starts a game, saves it and resumes it', (
    tester,
  ) async {
    final store = MemoryStore();
    final controller = _controller(store);
    await tester.runAsync(
      () => controller.startNew(SudokuDifficulty.easy, seed: 12),
    );
    expect(controller.hasSavedGame, isTrue);
    final state = controller.state!;
    final cell = state.puzzle.givens.indexWhere((value) => value == 0);
    controller.select(cell);
    controller.input(state.puzzle.solution[cell]);
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    final reloaded = _controller(store);
    await reloaded.load();
    expect(reloaded.hasSavedGame, isTrue);
    expect(reloaded.state!.values[cell], state.puzzle.solution[cell]);
    controller.dispose();
    reloaded.dispose();
  });

  testWidgets('winning records stats and clears the saved game', (
    tester,
  ) async {
    final store = MemoryStore();
    final controller = _controller(store);
    await tester.runAsync(
      () => controller.startNew(SudokuDifficulty.easy, seed: 21),
    );
    final puzzle = controller.state!.puzzle;
    for (var cell = 0; cell < 81; cell++) {
      if (puzzle.givens[cell] == 0) {
        controller.select(cell);
        controller.input(puzzle.solution[cell]);
      }
    }
    expect(controller.state!.status, GameStatus.won);
    expect(controller.result!.won, isTrue);
    expect(controller.stats.totalWon, 1);
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    expect(GameRepository(store).loadGame(), isNull);
    controller.dispose();
  });

  testWidgets('board and number pad render and react to taps', (tester) async {
    final controller = _controller(MemoryStore());
    await tester.runAsync(
      () => controller.startNew(SudokuDifficulty.easy, seed: 8),
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(brightness: Brightness.light),
        home: Scaffold(
          body: ListenableBuilder(
            listenable: controller,
            builder: (context, _) {
              return Column(
                children: <Widget>[
                  SudokuBoard(controller: controller, size: 360),
                  NumberPad(
                    state: controller.state!,
                    onDigit: controller.input,
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
    await tester.tapAt(
      tester.getTopLeft(find.byType(SudokuBoard)) + const Offset(20, 20),
    );
    await tester.pump();
    expect(controller.state!.selected, 0);
    expect(SudokuPalette.light.isDark, isFalse);
    await tester.pumpWidget(const SizedBox.shrink());
    controller.dispose();
  });
}
