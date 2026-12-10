import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

import '../auth/auth_module.dart';
import '../auth/credential_store.dart';
import '../auth/session_manager.dart';
import '../config/app_config.dart';
import '../consts/app_assets.dart';
import '../errors/global_error_handler.dart';
import '../localization/locale_controller.dart';
import '../localization/localization_module.dart';
import '../navigation/auth_redirect_guard.dart';
import '../navigation/core_router.dart';
import '../navigation/route_spec.dart';
import '../network/interceptors/auth_interceptor.dart';
import '../network/network_module.dart';
import '../presentation/feedback/app_feedback.dart';
import '../presentation/feedback/feedback_module.dart';
import '../storage/key_value_store.dart';
import '../storage/secure_key_value_store.dart';
import '../storage/storage_keys.dart';
import '../storage/storage_module.dart';
import '../theme/theme_controller.dart';
import '../theme/theme_module.dart';
import '../utils/logging/app_logger.dart';
import '../utils/utils_module.dart';
import 'core_locator.dart';

typedef CoreModule = Future<void> Function(GetIt locator);

class DevCore {
  DevCore._();

  static bool _initialized = false;
  static bool _initializing = false;
  static bool _uiReady = false;
  static CoreRouter? _router;

  static GetIt get locator => CoreLocator.instance;

  static bool get isInitialized => _initialized;

  static bool get isUiReady => _initialized || _uiReady;

  static CoreRouter get router {
    final current = _router;
    if (current == null) {
      throw StateError('DevCore.initialize must run before using router');
    }
    return current;
  }

  static Future<void> initializeUi({
    String appName = 'App',
    String assetBasePath = 'assets/',
    Locale? locale,
    ThemeMode themeMode = ThemeMode.system,
    GlobalKey<NavigatorState>? navigatorKey,
    bool enableLogging = false,
    List<CoreModule> modules = const <CoreModule>[],
  }) async {
    if (_initializing) {
      throw StateError('DevCore.initialize is already running.');
    }
    if (isUiReady) {
      return;
    }
    _initializing = true;
    try {
      AppAssets.configureBasePath(assetBasePath);
      await registerStorageDependencies(locator);
      await registerLoggingDependencies(
        locator,
        config: CoreConfig(
          baseUrl: '',
          appName: appName,
          enableLogging: enableLogging,
          assetBasePath: assetBasePath,
        ),
      );
      await registerThemeDependencies(locator);
      await registerLocalizationDependencies(locator);
      final store = locator<KeyValueStore>();
      if (themeMode != ThemeMode.system &&
          !store.containsKey(StorageKeys.themeMode)) {
        await locator<ThemeController>().setMode(themeMode);
      }
      if (locale != null && !store.containsKey(StorageKeys.locale)) {
        await locator<LocaleController>().setLocale(locale);
      }
      await registerFeedbackDependencies(locator, navigatorKey: navigatorKey);
      for (final module in modules) {
        await module(locator);
      }
      _uiReady = true;
    } catch (_) {
      _uiReady = false;
      try {
        await CoreLocator.reset();
      } catch (_) {}
      rethrow;
    } finally {
      _initializing = false;
    }
  }

  static Future<void> initialize({
    required CoreConfig config,
    Locale? locale,
    ThemeMode themeMode = ThemeMode.system,
    List<RouteSpec> routes = const <RouteSpec>[],
    String initialLocation = '/',
    List<NavigatorObserver> observers = const <NavigatorObserver>[],
    Set<String> publicPaths = const <String>{},
    String loginPath = '/login',
    String? postLoginPath,
    Map<String, String> roleHomePaths = const <String, String>{},
    bool preserveRequestedLocation = true,
    bool secureCredentials = false,
    bool installErrorHandlers = true,
    void Function(Object error, StackTrace? stackTrace)? onError,
    List<CoreModule> modules = const <CoreModule>[],
  }) async {
    if (_initializing) {
      throw StateError('DevCore.initialize is already running.');
    }
    _initializing = true;
    final preserved = <void Function(GetIt)>[];
    try {
      if (_initialized) {
        await reset();
      }
      _keep<KeyValueStore>(preserved);
      _keep<CredentialStore>(preserved);
      _keep<TokenRefresher>(preserved);
      _keep<LogSink>(preserved);
      _keep<AppFeedback>(preserved);
      if (installErrorHandlers) {
        GlobalErrorHandler.install(onError: onError);
      }
      AppAssets.configureBasePath(config.assetBasePath);
      await registerStorageDependencies(locator);
      await registerLoggingDependencies(locator, config: config);
      if (secureCredentials && !locator.isRegistered<CredentialStore>()) {
        final secureStore = await SecureKeyValueStore.create();
        final moved = await secureStore
            .adoptKeys(locator<KeyValueStore>(), <String>[
              StorageKeys.accessToken,
              StorageKeys.refreshToken,
              StorageKeys.accessTokenExpiry,
              StorageKeys.role,
            ]);
        if (!moved) {
          AppLogger.warning(
            'Some stored credentials could not be moved to secure storage '
            'and were left in SharedPreferences.',
            tag: 'security',
          );
        }
        locator.registerSingleton<CredentialStore>(
          CredentialStore(secureStore),
        );
      } else if (!secureCredentials && kReleaseMode) {
        AppLogger.warning(
          'Credentials are stored in SharedPreferences. '
          'Pass secureCredentials: true for production.',
          tag: 'security',
        );
      }
      await registerAuthDependencies(locator);
      await registerNetworkDependencies(locator, config: config);
      await registerThemeDependencies(locator);
      await registerLocalizationDependencies(locator);
      final store = locator<KeyValueStore>();
      if (themeMode != ThemeMode.system &&
          !store.containsKey(StorageKeys.themeMode)) {
        await locator<ThemeController>().setMode(themeMode);
      }
      if (locale != null && !store.containsKey(StorageKeys.locale)) {
        await locator<LocaleController>().setLocale(locale);
      }
      await registerFeedbackDependencies(locator);
      for (final module in modules) {
        await module(locator);
      }

      final guard = AuthRedirectGuard(
        session: locator<SessionManager>(),
        loginPath: loginPath,
        postLoginPath:
            postLoginPath ??
            (initialLocation == loginPath ? null : initialLocation),
        publicPaths: publicPaths,
        roleHomePaths: roleHomePaths,
        preserveRequestedLocation: preserveRequestedLocation,
      );
      final coreRouter = CoreRouter(
        routes: routes,
        initialLocation: initialLocation,
        refreshListenable: locator<SessionManager>(),
        redirect: guard.call,
        observers: observers,
      );
      locator.registerSingleton<CoreRouter>(coreRouter);
      _router = coreRouter;
      _initialized = true;
      _uiReady = false;
    } catch (_) {
      await _cleanupAfterFailure(preserved);
      rethrow;
    } finally {
      _initializing = false;
    }
  }

  static void _keep<T extends Object>(List<void Function(GetIt)> preserved) {
    if (!locator.isRegistered<T>()) {
      return;
    }
    final instance = locator<T>();
    preserved.add((target) {
      target.registerSingleton<T>(instance);
    });
  }

  static Future<void> _cleanupAfterFailure(
    List<void Function(GetIt)> preserved,
  ) async {
    try {
      _router?.dispose();
    } catch (_) {}
    _router = null;
    _initialized = false;
    _uiReady = false;
    GlobalErrorHandler.uninstall();
    try {
      await CoreLocator.reset();
    } catch (_) {}
    for (final restore in preserved) {
      restore(locator);
    }
  }

  static Future<void> reset() async {
    _router?.dispose();
    _router = null;
    _initialized = false;
    _uiReady = false;
    GlobalErrorHandler.uninstall();
    await CoreLocator.reset();
  }
}
