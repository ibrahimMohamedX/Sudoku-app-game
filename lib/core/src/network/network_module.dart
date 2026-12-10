import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';

import '../auth/credential_store.dart';
import '../auth/session_manager.dart';
import '../config/app_config.dart';
import '../localization/locale_controller.dart';
import 'api_client.dart';
import 'api_config.dart';
import 'dio_factory.dart';
import 'interceptors/auth_interceptor.dart';

Future<void> registerNetworkDependencies(
  GetIt locator, {
  required CoreConfig config,
}) async {
  if (locator.isRegistered<ApiClient>()) {
    return;
  }
  if (!locator.isRegistered<ApiConfig>()) {
    locator.registerLazySingleton<ApiConfig>(() => ApiConfig(config: config));
  }
  final TokenRefresher? refresher = locator.isRegistered<TokenRefresher>()
      ? locator<TokenRefresher>()
      : null;
  final factory = DioFactory(
    config: config,
    credentials: locator<CredentialStore>(),
    session: locator<SessionManager>(),
    refresher: refresher,
    languageResolver: () => locator.isRegistered<LocaleController>()
        ? locator<LocaleController>().locale.languageCode
        : null,
  );
  final dio = factory.raw;
  locator.registerSingleton<DioFactory>(factory);
  locator.registerLazySingleton<Dio>(() => dio);
  locator.registerLazySingleton<ApiClient>(() => DioApiClient(dio));
}
