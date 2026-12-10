import 'package:dio/dio.dart';

class LanguageInterceptor extends Interceptor {
  LanguageInterceptor(this.resolver);

  static const String headerName = 'Accept-Language';

  final String? Function() resolver;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (!options.headers.containsKey(headerName)) {
      final code = resolver();
      if (code != null && code.isNotEmpty) {
        options.headers[headerName] = code;
      }
    }
    handler.next(options);
  }
}
