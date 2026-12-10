abstract final class AppAssets {
  static String _basePath = 'assets/';

  static String get basePath => _basePath;

  static void configureBasePath(String path) {
    if (path.isEmpty) {
      return;
    }
    _basePath = path.endsWith('/') ? path : '$path/';
  }

  static String get logo => '${_basePath}images/logo.png';

  static String get placeholder => '${_basePath}images/placeholder.png';

  static String get watermark => '${_basePath}images/watermark.png';

  static String image(String file) => '${_basePath}images/$file';

  static String icon(String file) => '${_basePath}icons/$file';

  static String svg(String file) => '${_basePath}svg/$file';

  static String animation(String file) => '${_basePath}animations/$file';

  static String font(String file) => '${_basePath}fonts/$file';

  static String resolve(String relative) {
    return relative.startsWith('http://') || relative.startsWith('https://')
        ? relative
        : '$_basePath${relative.startsWith('/') ? relative.substring(1) : relative}';
  }
}
