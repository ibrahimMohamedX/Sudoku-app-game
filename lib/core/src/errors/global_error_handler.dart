import 'package:flutter/foundation.dart';

import '../utils/logging/app_logger.dart';

typedef GlobalErrorCallback = void Function(Object error, StackTrace? stack);

abstract final class GlobalErrorHandler {
  GlobalErrorHandler._();

  static bool _installed = false;
  static FlutterExceptionHandler? _previousFlutterHandler;
  static bool Function(Object error, StackTrace stack)?
  _previousPlatformHandler;

  static bool get isInstalled => _installed;

  static void install({GlobalErrorCallback? onError}) {
    if (_installed) {
      uninstall();
    }
    _previousFlutterHandler = FlutterError.onError;
    _previousPlatformHandler = PlatformDispatcher.instance.onError;

    FlutterError.onError = (FlutterErrorDetails details) {
      AppLogger.error(
        'Flutter framework error',
        error: details.exception,
        stackTrace: details.stack,
        tag: 'flutter',
      );
      onError?.call(details.exception, details.stack);
      _previousFlutterHandler?.call(details);
    };

    PlatformDispatcher.instance.onError = (Object error, StackTrace stack) {
      AppLogger.error(
        'Uncaught asynchronous error',
        error: error,
        stackTrace: stack,
        tag: 'platform',
      );
      onError?.call(error, stack);
      _previousPlatformHandler?.call(error, stack);
      return true;
    };
    _installed = true;
  }

  static void uninstall() {
    if (!_installed) {
      return;
    }
    FlutterError.onError = _previousFlutterHandler;
    PlatformDispatcher.instance.onError = _previousPlatformHandler;
    _previousFlutterHandler = null;
    _previousPlatformHandler = null;
    _installed = false;
  }
}
