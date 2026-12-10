import 'package:get_it/get_it.dart';
import 'package:sudoku/core/core.dart';

import 'data/game_repository.dart';
import 'presentation/controller/game_controller.dart';
import 'presentation/feedback/game_feedback.dart';

Future<void> registerGameDependencies(GetIt locator) async {
  locator.registerLazySingleton<GameRepository>(
    () => GameRepository(locator<KeyValueStore>()),
  );
  locator.registerLazySingleton<GameController>(() {
    late final GameController controller;
    final feedback = DeviceGameFeedback(
      soundEnabled: () => controller.settings.soundEnabled,
      hapticsEnabled: () => controller.settings.hapticsEnabled,
    );
    controller = GameController(
      repository: locator<GameRepository>(),
      feedback: feedback,
    );
    return controller;
  });
}
