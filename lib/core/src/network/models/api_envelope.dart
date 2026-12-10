import '../../errors/failure.dart';
import '../../errors/result.dart';
import '../api_client.dart';

class ApiEnvelope<T> {
  const ApiEnvelope({required this.result, this.message, this.status});

  final T? result;
  final String? message;
  final bool? status;

  factory ApiEnvelope.fromJson(Object? json, FromJson<T> fromJsonT) {
    if (json is! Map) {
      return ApiEnvelope<T>(result: null);
    }
    final map = Map<String, dynamic>.from(json);
    final status = map['status'] is bool ? map['status'] as bool : null;
    final message = _messageOf(map);
    final data = map['data'];
    final T? parsed = data == null ? null : fromJsonT(data);
    return ApiEnvelope<T>(result: parsed, message: message, status: status);
  }

  static String? _messageOf(Map<String, dynamic> map) {
    final message = map['message'];
    if (message is String && message.trim().isNotEmpty) {
      return message;
    }
    final error = map['error'];
    if (error is Map) {
      final errorMessage = error['message'];
      if (errorMessage is String && errorMessage.trim().isNotEmpty) {
        return errorMessage;
      }
    }
    return null;
  }

  Result<T?> toResult() {
    if (status == false) {
      return Err<T?>(
        ServerFailure(statusCode: 200, message: message ?? 'Request failed'),
      );
    }
    return Ok<T?>(result);
  }

  @override
  String toString() =>
      'ApiEnvelope(status: $status, message: $message, result: $result)';
}
