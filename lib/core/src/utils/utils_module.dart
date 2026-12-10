import 'package:get_it/get_it.dart';

import '../config/app_config.dart';
import 'logging/app_logger.dart';

Future<void> registerLoggingDependencies(
  GetIt locator, {
  CoreConfig? config,
}) async {
  final enableLogging = config?.enableLogging ?? false;
  final level = enableLogging ? LogLevel.debug : LogLevel.warning;
  if (locator.isRegistered<LogSink>()) {
    AppLogger.configure(
      level: level,
      sink: locator<LogSink>(),
      enableInRelease: true,
    );
    return;
  }
  AppLogger.configure(level: level, sink: const DeveloperLogSink());
}
