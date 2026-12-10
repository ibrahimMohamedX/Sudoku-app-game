import 'dart:typed_data';

import 'package:dio/dio.dart';

import '../errors/failure.dart';
import '../errors/result.dart';
import '../errors/server_exception.dart';
import '../utils/logging/app_logger.dart';
import 'interceptors/auth_interceptor.dart';
import 'interceptors/request_replay.dart';

typedef FromJson<T> = T Function(Object? json);

abstract interface class ApiClient {
  Future<Result<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    bool requiresAuth = true,
    FromJson<T>? parse,
  });

  Future<Result<T>> post<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Object? body,
    bool requiresAuth = true,
    FromJson<T>? parse,
  });

  Future<Result<T>> put<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Object? body,
    bool requiresAuth = true,
    FromJson<T>? parse,
  });

  Future<Result<T>> patch<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Object? body,
    bool requiresAuth = true,
    FromJson<T>? parse,
  });

  Future<Result<T>> delete<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Object? body,
    bool requiresAuth = true,
    FromJson<T>? parse,
  });

  Future<Result<Uint8List>> download(
    String path, {
    Map<String, dynamic>? queryParameters,
    bool requiresAuth = true,
  });

  Future<Result<T>> upload<T>(
    String path, {
    required String field,
    required List<int> bytes,
    required String filename,
    Map<String, dynamic>? fields,
    bool requiresAuth = true,
    FromJson<T>? parse,
    ProgressCallback? onSendProgress,
  });
}

class DioApiClient implements ApiClient {
  DioApiClient(this._dio);

  final Dio _dio;

  Options _options({
    bool requiresAuth = true,
    ResponseType? responseType,
    String? contentType,
    Object? Function()? bodyBuilder,
  }) {
    return Options(
      extra: {
        AuthInterceptor.requiresAuthKey: requiresAuth,
        RequestReplay.bodyBuilderKey: ?bodyBuilder,
      },
      responseType: responseType,
      contentType: contentType,
    );
  }

  Future<Result<T>> _execute<T>(
    Future<Response<dynamic>> Function() action,
    FromJson<T>? parse,
  ) async {
    try {
      final response = await action();
      return Ok<T>(_parse<T>(response.data, parse));
    } on DioException catch (error) {
      return Err<T>(Failure.from(error));
    } on ServerException catch (exception) {
      return Err<T>(exception.failure);
    } on Failure catch (failure) {
      return Err<T>(failure);
    } catch (error, stackTrace) {
      AppLogger.error(
        'Response mapping failed',
        error: error,
        stackTrace: stackTrace,
        tag: 'api',
      );
      return Err<T>(const ParseFailure(message: 'Invalid server response'));
    }
  }

  T _parse<T>(Object? data, FromJson<T>? parse) {
    final mapper = parse;
    if (mapper != null) {
      return mapper(data);
    }
    if (data is T) {
      return data;
    }
    throw FormatException('Expected $T but response is ${data.runtimeType}');
  }

  @override
  Future<Result<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    bool requiresAuth = true,
    FromJson<T>? parse,
  }) async {
    return _execute<T>(
      () => _dio.get<dynamic>(
        path,
        queryParameters: queryParameters,
        options: _options(requiresAuth: requiresAuth),
      ),
      parse,
    );
  }

  @override
  Future<Result<T>> post<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Object? body,
    bool requiresAuth = true,
    FromJson<T>? parse,
  }) async {
    return _execute<T>(
      () => _dio.post<dynamic>(
        path,
        queryParameters: queryParameters,
        data: body,
        options: _options(requiresAuth: requiresAuth),
      ),
      parse,
    );
  }

  @override
  Future<Result<T>> put<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Object? body,
    bool requiresAuth = true,
    FromJson<T>? parse,
  }) async {
    return _execute<T>(
      () => _dio.put<dynamic>(
        path,
        queryParameters: queryParameters,
        data: body,
        options: _options(requiresAuth: requiresAuth),
      ),
      parse,
    );
  }

  @override
  Future<Result<T>> patch<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Object? body,
    bool requiresAuth = true,
    FromJson<T>? parse,
  }) async {
    return _execute<T>(
      () => _dio.patch<dynamic>(
        path,
        queryParameters: queryParameters,
        data: body,
        options: _options(requiresAuth: requiresAuth),
      ),
      parse,
    );
  }

  @override
  Future<Result<T>> delete<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Object? body,
    bool requiresAuth = true,
    FromJson<T>? parse,
  }) async {
    return _execute<T>(
      () => _dio.delete<dynamic>(
        path,
        queryParameters: queryParameters,
        data: body,
        options: _options(requiresAuth: requiresAuth),
      ),
      parse,
    );
  }

  @override
  Future<Result<Uint8List>> download(
    String path, {
    Map<String, dynamic>? queryParameters,
    bool requiresAuth = true,
  }) async {
    try {
      final response = await _dio.get<List<int>>(
        path,
        queryParameters: queryParameters,
        options: _options(
          requiresAuth: requiresAuth,
          responseType: ResponseType.bytes,
        ),
      );
      final data = response.data;
      if (data is Uint8List) {
        return Ok<Uint8List>(data);
      }
      if (data is List<int>) {
        return Ok<Uint8List>(Uint8List.fromList(data));
      }
      return Err<Uint8List>(
        const ParseFailure(message: 'Download returned no bytes'),
      );
    } on DioException catch (error) {
      return Err<Uint8List>(Failure.from(error));
    } catch (error, stackTrace) {
      AppLogger.error(
        'Download failed',
        error: error,
        stackTrace: stackTrace,
        tag: 'api',
      );
      return Err<Uint8List>(Failure.from(error));
    }
  }

  @override
  Future<Result<T>> upload<T>(
    String path, {
    required String field,
    required List<int> bytes,
    required String filename,
    Map<String, dynamic>? fields,
    bool requiresAuth = true,
    FromJson<T>? parse,
    ProgressCallback? onSendProgress,
  }) async {
    FormData buildForm() {
      return FormData.fromMap(<String, dynamic>{
        ...?fields,
        field: MultipartFile.fromBytes(bytes, filename: filename),
      });
    }

    return _execute<T>(
      () => _dio.post<dynamic>(
        path,
        data: buildForm(),
        options: _options(requiresAuth: requiresAuth, bodyBuilder: buildForm),
        onSendProgress: onSendProgress,
      ),
      parse,
    );
  }
}
