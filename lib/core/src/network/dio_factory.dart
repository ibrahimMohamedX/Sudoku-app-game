import 'package:dio/dio.dart';

import '../auth/credential_store.dart';
import '../auth/session_manager.dart';
import '../config/app_config.dart';
import 'api_config.dart';
import 'interceptors/auth_interceptor.dart';
import 'interceptors/language_interceptor.dart';
import 'interceptors/logging_interceptor.dart';
import 'interceptors/retry_interceptor.dart';

class DioFactory {
  DioFactory({
    required this.config,
    required this.credentials,
    required this.session,
    TokenRefresher? refresher,
    this.languageResolver,
  }) : _tokenRefresher = refresher;

  final CoreConfig config;
  final CredentialStore credentials;
  final SessionManager session;
  final String? Function()? languageResolver;
  final TokenRefresher? _tokenRefresher;

  Dio? _dio;

  Dio get raw => _dio ??= build();

  Dio build() {
    final apiConfig = ApiConfig(config: config);
    final dio = Dio(
      BaseOptions(
        baseUrl: apiConfig.baseUrl,
        connectTimeout: config.connectTimeout,
        sendTimeout: config.sendTimeout,
        receiveTimeout: config.receiveTimeout,
        followRedirects: true,
        headers: apiConfig.defaultHeaders,
      ),
    );
    final resolver = languageResolver;
    if (config.sendLanguageHeader && resolver != null) {
      dio.interceptors.add(LanguageInterceptor(resolver));
    }
    dio.interceptors.add(
      AuthInterceptor(
        credentials: credentials,
        session: session,
        refresher: _tokenRefresher,
        resend: (options) => dio.fetch<dynamic>(options),
        exemptPaths: config.authExemptPaths,
      ),
    );
    if (config.enableRetry && config.maxRetries > 0) {
      dio.interceptors.add(
        RetryInterceptor(maxRetries: config.maxRetries, dio: dio),
      );
    }
    if (config.enableLogging) {
      dio.interceptors.add(LoggingInterceptor());
    }
    return dio;
  }
}
