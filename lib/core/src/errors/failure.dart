import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';

import 'server_exception.dart';
import 'socket_error_stub.dart' if (dart.library.io) 'socket_error_io.dart';

sealed class Failure {
  final int statusCode;
  final String message;

  const Failure({this.statusCode = 0, required this.message});

  static Failure from(Object? error) {
    if (error is Failure) return error;
    if (error is ServerException) return error.failure;
    if (error is DioException) return _fromDio(error);
    if (isSocketError(error)) {
      return const NetworkFailure(message: 'No internet connection');
    }
    if (error is TimeoutException) {
      return const TimeoutFailure(message: 'Connection timeout');
    }
    if (error is FormatException) {
      return const ParseFailure(message: 'Invalid server response');
    }
    return UnknownFailure(message: error.toString());
  }

  static Failure fromResponse(int statusCode, dynamic data) {
    final message = _messageOf(data) ?? _fallbackMessage(statusCode);
    if (statusCode == 401 || statusCode == 403) {
      return AuthFailure(statusCode: statusCode, message: message);
    }
    return ServerFailure(statusCode: statusCode, message: message);
  }

  static Failure _fromDio(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionError:
        return const NetworkFailure(message: 'No internet connection');
      case DioExceptionType.badCertificate:
        return const NetworkFailure(message: 'Secure connection failed');
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return const TimeoutFailure(message: 'Connection timeout');
      case DioExceptionType.cancel:
        return const CancelFailure();
      case DioExceptionType.badResponse:
        return fromResponse(
          error.response?.statusCode ?? 0,
          error.response?.data,
        );
      case DioExceptionType.unknown:
        final inner = error.error;
        if (isSocketError(inner)) {
          return const NetworkFailure(message: 'No internet connection');
        }
        if (inner is TimeoutException) {
          return const TimeoutFailure(message: 'Connection timeout');
        }
        if (inner is FormatException) {
          return const ParseFailure(message: 'Invalid server response');
        }
        if (inner is TypeError) {
          return const ParseFailure(
            message: 'Unable to process the server response',
          );
        }
        return UnknownFailure(
          message:
              error.message ??
              (inner != null ? inner.toString() : 'Unexpected error'),
        );
    }
  }

  static String? _messageOf(dynamic data) {
    if (data is Map) {
      for (final key in const ['message', 'error', 'detail', 'details']) {
        final message = _textOf(data[key]);
        if (message != null) return message;
      }
      final messages = data['messages'];
      if (messages is List && messages.isNotEmpty) {
        final first = messages.first;
        final message = _textOf(first is Map ? first['message'] : first);
        if (message != null) return message;
      }
      return null;
    }
    if (data is List<int>) {
      return _messageOf(utf8.decode(data, allowMalformed: true));
    }
    if (data is String) {
      final trimmed = data.trim();
      if (trimmed.isEmpty) return null;
      if (trimmed.startsWith('{') || trimmed.startsWith('[')) {
        try {
          return _messageOf(jsonDecode(trimmed));
        } on FormatException {
          return trimmed;
        }
      }
      return trimmed;
    }
    return _textOf(data);
  }

  static String? _textOf(dynamic value) {
    if (value is String) {
      final trimmed = value.trim();
      return trimmed.isEmpty ? null : trimmed;
    }
    if (value is Map) return _textOf(value['message']);
    return null;
  }

  static String fallbackMessageFor(int statusCode) =>
      _fallbackMessage(statusCode);

  static String _fallbackMessage(int statusCode) {
    if (statusCode == 0) return 'Unexpected error occurred';
    if (statusCode >= 500) return 'Server error, please try again';
    return switch (statusCode) {
      400 => 'Bad request',
      401 => 'Session expired, please login again',
      403 => 'You do not have permission for this action',
      404 => 'Not found',
      405 => 'Method not allowed',
      409 => 'Conflict with current state',
      413 => 'Uploaded data is too large',
      422 => 'Validation failed',
      429 => 'Too many requests, please try again later',
      _ => 'Request failed',
    };
  }

  @override
  String toString() => '$runtimeType($statusCode): $message';
}

class ServerFailure extends Failure {
  const ServerFailure({required super.statusCode, required super.message});
}

class AuthFailure extends Failure {
  const AuthFailure({required super.statusCode, required super.message});
}

class NetworkFailure extends Failure {
  const NetworkFailure({required super.message});
}

class TimeoutFailure extends Failure {
  const TimeoutFailure({required super.message});
}

class ParseFailure extends Failure {
  const ParseFailure({required super.message});
}

class CancelFailure extends Failure {
  const CancelFailure() : super(message: 'Request cancelled');
}

class UnknownFailure extends Failure {
  const UnknownFailure({required super.message});
}
