import 'package:get_it/get_it.dart';

import 'key_value_store.dart';
import 'prefs_key_value_store.dart';

Future<void> registerStorageDependencies(GetIt locator) async {
  if (locator.isRegistered<KeyValueStore>()) {
    return;
  }
  final store = await PrefsKeyValueStore.create();
  locator.registerSingleton<KeyValueStore>(store);
}
