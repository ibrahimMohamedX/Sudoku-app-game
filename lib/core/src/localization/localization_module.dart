import 'package:get_it/get_it.dart';

import '../storage/key_value_store.dart';
import 'locale_controller.dart';

Future<void> registerLocalizationDependencies(GetIt locator) async {
  if (locator.isRegistered<LocaleController>()) {
    return;
  }
  final controller = LocaleController(store: locator<KeyValueStore>());
  await controller.load();
  locator.registerSingleton<LocaleController>(
    controller,
    dispose: (value) {
      value.dispose();
    },
  );
}
