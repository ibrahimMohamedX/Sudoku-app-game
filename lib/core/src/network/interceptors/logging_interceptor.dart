import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../errors/failure.dart';
import '../../utils/logging/app_logger.dart';

class LoggingInterceptor extends Interceptor {
  static const int _maxBodyLength = 4000;
  static const int _maxStackFrames = 12;
  static const String _tag = 'http';
  static const String _line =
      '┌─────────────────────────────────────────────────────';
  static const String _footer =
      '└─────────────────────────────────────────────────────';

  static const String redactedValue = '***';

  static const Set<String> _sensitiveHeaders = <String>{
    'authorization',
    'proxy-authorization',
    'cookie',
    'set-cookie',
    'x-api-key',
  };

  static const Set<String> _sensitiveExactKeys = <String>{'pin', 'otp', 'cvv'};

  static const List<String> _sensitiveKeyFragments = <String>[
    'password',
    'passwd',
    'secret',
    'token',
    'authorization',
    'apikey',
    'api_key',
  ];

  @visibleForTesting
  static bool isSensitiveKey(String key) {
    final lower = key.toLowerCase();
    if (_sensitiveExactKeys.contains(lower)) {
      return true;
    }
    return _sensitiveKeyFragments.any((fragment) => lower.contains(fragment));
  }

  @visibleForTesting
  static Object? redact(Object? data) {
    if (data is Map) {
      return <String, Object?>{
        for (final entry in data.entries)
          '${entry.key}': isSensitiveKey('${entry.key}')
              ? redactedValue
              : redact(entry.value),
      };
    }
    if (data is List) {
      return data.map<Object?>(redact).toList();
    }
    return data;
  }

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    AppLogger.debug(
      '$_line\n'
      '│ [REQUEST] ${options.method} ${options.uri}\n'
      '│ headers: ${_formatHeaders(options.headers)}\n'
      '│ body: ${_formatBody(options.data)}\n'
      '$_footer',
      tag: _tag,
    );
    handler.next(options);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    AppLogger.debug(
      '$_line\n'
      '│ [RESPONSE] ${response.statusCode} ${response.requestOptions.method} '
      '${response.requestOptions.uri}\n'
      '│ body: ${_formatBody(response.data)}\n'
      '$_footer',
      tag: _tag,
    );
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final failure = Failure.from(err);
    AppLogger.warning(
      '$_line\n'
      '│ [ERROR] ${err.requestOptions.method} ${err.requestOptions.uri}\n'
      '│ type: ${err.type.name}\n'
      '│ status: ${err.response?.statusCode}\n'
      '│ dio message: ${err.message}\n'
      '│ response body: ${_formatBody(err.response?.data)}\n'
      '│ failure: ${failure.runtimeType} → ${failure.message}\n'
      '│ source: ${_formatTrace(err.stackTrace)}\n'
      '$_footer',
      tag: _tag,
    );
    handler.next(err);
  }

  String _formatHeaders(Map<String, dynamic> headers) {
    if (headers.isEmpty) {
      return '{}';
    }
    return headers.entries
        .map((entry) {
          final hidden = _sensitiveHeaders.contains(entry.key.toLowerCase());
          return '${entry.key}: ${hidden ? redactedValue : entry.value}';
        })
        .join(' | ');
  }

  String _formatBody(Object? data) {
    if (data == null) {
      return 'null';
    }
    if (data is FormData) {
      final fields = data.fields
          .map(
            (entry) =>
                '${entry.key}='
                '${isSensitiveKey(entry.key) ? redactedValue : entry.value}',
          )
          .join(', ');
      final files = data.files
          .map(
            (entry) =>
                '${entry.key}=${entry.value.filename}'
                '(${entry.value.length}B)',
          )
          .join(', ');
      return 'FormData { fields: {$fields}, files: [$files] }';
    }
    if (data is List<int>) {
      return 'bytes(${data.length})';
    }
    String body;
    try {
      body = const JsonEncoder.withIndent('  ').convert(redact(data));
    } catch (_) {
      body = data.toString();
    }
    return _truncate(body);
  }

  String _truncate(String text) {
    if (text.length <= _maxBodyLength) {
      return text;
    }
    return '${text.substring(0, _maxBodyLength)}... '
        '<truncated, ${text.length} chars total>';
  }

  String _formatTrace(StackTrace? trace) {
    if (trace == null) {
      return 'unavailable';
    }
    final frames = trace.toString().split('\n');
    if (frames.length <= _maxStackFrames) {
      return trace.toString();
    }
    return '${frames.take(_maxStackFrames).join('\n')}\n... '
        '<truncated, ${frames.length} frames total>';
  }
}
