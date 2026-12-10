import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';

enum LogLevel { none, debug, info, warning, error }

abstract interface class LogSink {
  void log(
    LogLevel level,
    String message, {
    Object? error,
    StackTrace? stackTrace,
    String? tag,
  });
}

class DeveloperLogSink implements LogSink {
  const DeveloperLogSink();

  @override
  void log(
    LogLevel level,
    String message, {
    Object? error,
    StackTrace? stackTrace,
    String? tag,
  }) {
    developer.log(
      message,
      name: tag ?? 'dev_core',
      level: switch (level) {
        LogLevel.none => 0,
        LogLevel.debug => 500,
        LogLevel.info => 800,
        LogLevel.warning => 900,
        LogLevel.error => 1000,
      },
      error: error,
      stackTrace: stackTrace,
    );
  }
}

abstract final class AppLogger {
  static LogLevel _level = LogLevel.info;
  static LogSink _sink = const DeveloperLogSink();
  static bool _enableInRelease = false;

  static void configure({
    required LogLevel level,
    LogSink? sink,
    bool enableInRelease = false,
  }) {
    _level = level;
    if (sink != null) {
      _sink = sink;
    }
    _enableInRelease = enableInRelease;
  }

  static bool get _isEnabled =>
      _level != LogLevel.none && (kDebugMode || _enableInRelease);

  static void debug(
    String message, {
    Object? error,
    StackTrace? stackTrace,
    String? tag,
  }) {
    _log(
      LogLevel.debug,
      message,
      error: error,
      stackTrace: stackTrace,
      tag: tag,
    );
  }

  static void info(
    String message, {
    Object? error,
    StackTrace? stackTrace,
    String? tag,
  }) {
    _log(
      LogLevel.info,
      message,
      error: error,
      stackTrace: stackTrace,
      tag: tag,
    );
  }

  static void warning(
    String message, {
    Object? error,
    StackTrace? stackTrace,
    String? tag,
  }) {
    _log(
      LogLevel.warning,
      message,
      error: error,
      stackTrace: stackTrace,
      tag: tag,
    );
  }

  static void error(
    String message, {
    Object? error,
    StackTrace? stackTrace,
    String? tag,
  }) {
    _log(
      LogLevel.error,
      message,
      error: error,
      stackTrace: stackTrace,
      tag: tag,
    );
  }

  static void _log(
    LogLevel level,
    String message, {
    Object? error,
    StackTrace? stackTrace,
    String? tag,
  }) {
    if (!_isEnabled || level.index < _level.index) {
      return;
    }
    _sink.log(level, message, error: error, stackTrace: stackTrace, tag: tag);
  }
}
