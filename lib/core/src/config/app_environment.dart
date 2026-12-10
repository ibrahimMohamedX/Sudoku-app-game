enum AppEnvironment { development, staging, production }

extension AppEnvironmentX on AppEnvironment {
  String get label => switch (this) {
    AppEnvironment.development => 'development',
    AppEnvironment.staging => 'staging',
    AppEnvironment.production => 'production',
  };

  bool get isProduction => this == AppEnvironment.production;

  bool get isDevelopment => this == AppEnvironment.development;
}
