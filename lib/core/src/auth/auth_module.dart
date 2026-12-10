import 'package:get_it/get_it.dart';

import '../storage/key_value_store.dart';
import 'credential_store.dart';
import 'session_manager.dart';

Future<void> registerAuthDependencies(GetIt locator) async {
  if (!locator.isRegistered<CredentialStore>()) {
    locator.registerSingleton<CredentialStore>(
      CredentialStore(locator<KeyValueStore>()),
    );
  }
  if (locator.isRegistered<SessionManager>()) {
    return;
  }
  final session = SessionManager(locator<CredentialStore>());
  try {
    await session.restore();
  } catch (_) {
    session.dispose();
    rethrow;
  }
  locator.registerSingleton<SessionManager>(
    session,
    dispose: (value) {
      value.dispose();
    },
  );
}
