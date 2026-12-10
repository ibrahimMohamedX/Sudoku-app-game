class CoreConfig {
  const CoreConfig({
    required this.baseUrl,
    required this.appName,
    this.connectTimeout = const Duration(seconds: 30),
    this.sendTimeout = const Duration(minutes: 1),
    this.receiveTimeout = const Duration(minutes: 1),
    this.enableLogging = false,
    this.enableRetry = false,
    this.maxRetries = 2,
    this.sendTimezoneHeader = false,
    this.assetBasePath = 'assets/',
    this.authExemptPaths = const <String>['auth/login', 'auth/refresh'],
    this.sendLanguageHeader = true,
  });

  final String baseUrl;
  final String appName;
  final Duration connectTimeout;
  final Duration sendTimeout;
  final Duration receiveTimeout;
  final bool enableLogging;
  final bool enableRetry;
  final int maxRetries;
  final bool sendTimezoneHeader;
  final String assetBasePath;
  final List<String> authExemptPaths;
  final bool sendLanguageHeader;

  CoreConfig copyWith({
    String? baseUrl,
    String? appName,
    Duration? connectTimeout,
    Duration? sendTimeout,
    Duration? receiveTimeout,
    bool? enableLogging,
    bool? enableRetry,
    int? maxRetries,
    bool? sendTimezoneHeader,
    String? assetBasePath,
    List<String>? authExemptPaths,
    bool? sendLanguageHeader,
  }) {
    return CoreConfig(
      baseUrl: baseUrl ?? this.baseUrl,
      appName: appName ?? this.appName,
      connectTimeout: connectTimeout ?? this.connectTimeout,
      sendTimeout: sendTimeout ?? this.sendTimeout,
      receiveTimeout: receiveTimeout ?? this.receiveTimeout,
      enableLogging: enableLogging ?? this.enableLogging,
      enableRetry: enableRetry ?? this.enableRetry,
      maxRetries: maxRetries ?? this.maxRetries,
      sendTimezoneHeader: sendTimezoneHeader ?? this.sendTimezoneHeader,
      assetBasePath: assetBasePath ?? this.assetBasePath,
      authExemptPaths: authExemptPaths ?? this.authExemptPaths,
      sendLanguageHeader: sendLanguageHeader ?? this.sendLanguageHeader,
    );
  }

  @override
  String toString() =>
      'CoreConfig(appName: $appName, baseUrl: $baseUrl, logging: $enableLogging, retry: $enableRetry)';
}
