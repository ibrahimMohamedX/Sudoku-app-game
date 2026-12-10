abstract final class StorageKeys {
  static const String accessToken = 'core_access_token';
  static const String refreshToken = 'core_refresh_token';
  static const String accessTokenExpiry = 'core_access_token_expiry';
  static const String role = 'core_role';
  static const String locale = 'core_locale';
  static const String themeMode = 'core_theme_mode';
  static const String firstRun = 'core_first_run';
  static const String appVersion = 'core_app_version';
  static const String printers = 'core_printers';

  static String scoped(String scope, String key) => '$scope.$key';
}
