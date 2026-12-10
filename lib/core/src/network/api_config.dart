import '../config/app_config.dart';

class ApiConfig {
  const ApiConfig({required this.config});

  final CoreConfig config;

  String get baseUrl => config.baseUrl;

  Map<String, String> get defaultHeaders {
    final headers = <String, String>{'Accept': 'application/json'};
    if (config.sendTimezoneHeader) {
      headers['accept-timezone'] = DateTime.now().timeZoneName;
    }
    return headers;
  }
}
