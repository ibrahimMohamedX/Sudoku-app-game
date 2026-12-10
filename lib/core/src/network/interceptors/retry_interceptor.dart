import 'dart:async';
import 'dart:math' as math;

import 'package:dio/dio.dart';

import 'request_replay.dart';

class RetryInterceptor extends Interceptor {
  RetryInterceptor({
    required this.maxRetries,
    required Dio dio,
    this.baseDelay = const Duration(milliseconds: 400),
    this.maxDelay = const Duration(seconds: 5),
  }) : _client = dio;

  static const String attemptKey = 'core_retry_attempt';

  static const Set<String> _idempotentMethods = <String>{
    'GET',
    'HEAD',
    'OPTIONS',
    'PUT',
    'DELETE',
  };

  final int maxRetries;
  final Duration baseDelay;
  final Duration maxDelay;
  final Dio _client;

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final isReplay = err.requestOptions.extra.containsKey(attemptKey);
    if (isReplay || maxRetries <= 0 || !_isRetriable(err)) {
      handler.next(err);
      return;
    }
    unawaited(_retry(err, handler));
  }

  bool _isRetriable(DioException err) {
    final method = err.requestOptions.method.toUpperCase();
    final idempotent = _idempotentMethods.contains(method);
    return switch (err.type) {
      DioExceptionType.connectionTimeout => true,
      DioExceptionType.connectionError ||
      DioExceptionType.receiveTimeout => idempotent,
      _ => false,
    };
  }

  Duration _delayFor(int attempt) {
    final millis = baseDelay.inMilliseconds * (1 << (attempt - 1));
    return Duration(milliseconds: math.min(millis, maxDelay.inMilliseconds));
  }

  Future<void> _retry(
    DioException first,
    ErrorInterceptorHandler handler,
  ) async {
    final options = first.requestOptions;
    var lastError = first;
    try {
      for (var attempt = 1; attempt <= maxRetries; attempt++) {
        await Future<void>.delayed(_delayFor(attempt));
        options.extra[attemptKey] = attempt;
        RequestReplay.prepare(options);
        try {
          final response = await _client.fetch<dynamic>(options);
          handler.resolve(response);
          return;
        } on DioException catch (error) {
          lastError = error;
          if (!_isRetriable(error)) {
            break;
          }
        }
      }
    } catch (_) {
      handler.next(lastError);
      return;
    }
    handler.next(lastError);
  }
}
