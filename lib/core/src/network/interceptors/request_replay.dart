import 'package:dio/dio.dart';

abstract final class RequestReplay {
  RequestReplay._();

  static const String bodyBuilderKey = 'core_body_builder';

  static void prepare(RequestOptions options) {
    final builder = options.extra[bodyBuilderKey];
    if (builder is Object? Function()) {
      options.data = builder();
    }
  }
}
