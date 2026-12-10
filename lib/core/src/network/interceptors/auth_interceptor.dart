import 'dart:async';

import 'package:dio/dio.dart';

import '../../auth/credential_store.dart';
import '../../auth/session_manager.dart';
import '../../errors/failure.dart';
import 'request_replay.dart';

typedef TokenRefresher = Future<String?> Function();

typedef RequestResender =
    Future<Response<dynamic>> Function(RequestOptions options);

class AuthInterceptor extends Interceptor {
  AuthInterceptor({
    required this.credentials,
    required this.session,
    TokenRefresher? refresher,
    RequestResender? resend,
    this.exemptPaths = const <String>['auth/login', 'auth/refresh'],
  }) : _tokenRefresher = refresher,
       _requestResender = resend;

  static const String requiresAuthKey = 'requires_auth';
  static const String retriedKey = 'core_auth_retried';

  final CredentialStore credentials;
  final SessionManager session;
  final List<String> exemptPaths;
  final TokenRefresher? _tokenRefresher;
  final RequestResender? _requestResender;

  Future<String?>? _inflightRefresh;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final requiresAuth = options.extra[requiresAuthKey] as bool? ?? true;
    if (requiresAuth) {
      final token = credentials.accessToken;
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    unawaited(_handleAuthError(err, handler));
  }

  Future<void> _handleAuthError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    Response<dynamic>? recovered;
    DioException outgoing = err;
    try {
      if (_isAuthFailure(err)) {
        final recovery = await _recover(err);
        recovered = recovery.response;
        outgoing = recovery.error ?? err;
      }
    } catch (_) {
      outgoing = err;
    }
    if (recovered != null) {
      handler.resolve(recovered);
    } else {
      handler.next(outgoing);
    }
  }

  bool _isAuthFailure(DioException err) {
    final options = err.requestOptions;
    if (err.response?.statusCode != 401) {
      return false;
    }
    if (!options.headers.containsKey('Authorization')) {
      return false;
    }
    final path = options.path;
    return !exemptPaths.any((exempt) => path.contains(exempt));
  }

  Future<_Recovery> _recover(DioException err) async {
    final options = err.requestOptions;
    if (options.extra[retriedKey] == true) {
      await _expireSession();
      return const _Recovery();
    }

    final refresher = _tokenRefresher;
    final resend = _requestResender;
    if (refresher == null || resend == null) {
      await _expireSession();
      return const _Recovery();
    }

    final currentToken = credentials.accessToken;
    if (currentToken == null || currentToken.isEmpty) {
      await _expireSession();
      return const _Recovery();
    }

    final alreadyRefreshed =
        options.headers['Authorization'] != 'Bearer $currentToken';
    if (!alreadyRefreshed) {
      String? newToken;
      try {
        newToken = await _refreshOnce(refresher);
      } catch (error) {
        final failure = Failure.from(error);
        final transient =
            failure is NetworkFailure || failure is TimeoutFailure;
        if (!transient) {
          await _expireSession();
        }
        return const _Recovery();
      }
      if (newToken == null || newToken.isEmpty) {
        await _expireSession();
        return const _Recovery();
      }
      if (session.state.accessToken != newToken) {
        if (credentials.accessToken == newToken) {
          await session.syncFromStore();
        } else {
          await session.updateTokens(accessToken: newToken);
        }
      }
    }

    return _replay(options, resend);
  }

  Future<String?> _refreshOnce(TokenRefresher refresher) {
    final existing = _inflightRefresh;
    if (existing != null) {
      return existing;
    }
    final future = Future<String?>.sync(refresher).whenComplete(() {
      _inflightRefresh = null;
    });
    _inflightRefresh = future;
    return future;
  }

  Future<_Recovery> _replay(
    RequestOptions options,
    RequestResender resend,
  ) async {
    options.extra[retriedKey] = true;
    RequestReplay.prepare(options);
    try {
      final response = await resend(options);
      return _Recovery(response: response);
    } on DioException catch (retryError) {
      return _Recovery(error: retryError);
    }
  }

  Future<void> _expireSession() async {
    try {
      await session.expire();
    } catch (_) {
      return;
    }
  }
}

class _Recovery {
  const _Recovery({this.response, this.error});

  final Response<dynamic>? response;
  final DioException? error;
}
