import 'package:get_it/get_it.dart';

import '../storage/key_value_store.dart';
import 'theme_controller.dart';

Future<void> registerThemeDependencies(GetIt locator) async {
  if (locator.isRegistered<ThemeController>()) {
    return;
  }
  final controller = ThemeController(store: locator<KeyValueStore>());
  await controller.load();
  locator.registerSingleton<ThemeController>(
    controller,
    dispose: (value) {
      value.dispose();
    },
  );
}
