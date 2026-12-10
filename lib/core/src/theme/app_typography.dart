import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_text_styles.dart';

@immutable
class AppTypography extends ThemeExtension<AppTypography> {
  const AppTypography({
    this.latinFamily,
    this.arabicFamily,
    this.fallback = const <String>[],
    this.scale = 1,
    this.arabicLineHeightBoost = 0.06,
  });

  final String? latinFamily;
  final String? arabicFamily;
  final List<String> fallback;
  final double scale;
  final double arabicLineHeightBoost;

  static bool isArabicLike(Locale? locale) {
    final code = locale?.languageCode;
    return code == 'ar' || code == 'fa' || code == 'ur' || code == 'ps';
  }

  String? familyFor(Locale? locale) {
    return isArabicLike(locale)
        ? (arabicFamily ?? latinFamily)
        : (latinFamily ?? arabicFamily);
  }

  List<String>? fallbackFor(Locale? locale) {
    final primary = familyFor(locale);
    final other = isArabicLike(locale) ? latinFamily : arabicFamily;
    final ordered = <String>[?other, ...fallback];
    final result = <String>[];
    for (final family in ordered) {
      if (family != primary && !result.contains(family)) {
        result.add(family);
      }
    }
    return result.isEmpty ? null : result;
  }

  TextStyle adapt(TextStyle style, {bool arabic = false}) {
    final size = style.fontSize;
    return style.copyWith(
      fontSize: size == null ? null : size * scale,
      height: (style.height ?? 1.4) + (arabic ? arabicLineHeightBoost : 0.0),
    );
  }

  AppResolvedStyles styles(Locale? locale) {
    return AppResolvedStyles._(this, isArabicLike(locale));
  }

  TextTheme textTheme({required Color color, Locale? locale}) {
    final arabic = isArabicLike(locale);
    TextStyle? resolve(TextStyle? style) {
      return style == null ? null : adapt(style, arabic: arabic);
    }

    const base = AppTextStyles.textTheme;
    return TextTheme(
      displayLarge: resolve(base.displayLarge),
      displayMedium: resolve(base.displayMedium),
      displaySmall: resolve(base.displaySmall),
      headlineLarge: resolve(base.headlineLarge),
      headlineMedium: resolve(base.headlineMedium),
      headlineSmall: resolve(base.headlineSmall),
      titleLarge: resolve(base.titleLarge),
      titleMedium: resolve(base.titleMedium),
      titleSmall: resolve(base.titleSmall),
      bodyLarge: resolve(base.bodyLarge),
      bodyMedium: resolve(base.bodyMedium),
      bodySmall: resolve(base.bodySmall),
      labelLarge: resolve(base.labelLarge),
      labelMedium: resolve(base.labelMedium),
      labelSmall: resolve(base.labelSmall),
    ).apply(bodyColor: color, displayColor: color);
  }

  static AppTypography of(BuildContext context) {
    return Theme.of(context).extension<AppTypography>() ??
        const AppTypography();
  }

  @override
  AppTypography copyWith({
    String? latinFamily,
    String? arabicFamily,
    List<String>? fallback,
    double? scale,
    double? arabicLineHeightBoost,
  }) {
    return AppTypography(
      latinFamily: latinFamily ?? this.latinFamily,
      arabicFamily: arabicFamily ?? this.arabicFamily,
      fallback: fallback ?? this.fallback,
      scale: scale ?? this.scale,
      arabicLineHeightBoost:
          arabicLineHeightBoost ?? this.arabicLineHeightBoost,
    );
  }

  @override
  AppTypography lerp(ThemeExtension<AppTypography>? other, double t) {
    if (other is! AppTypography) {
      return this;
    }
    final early = t < 0.5;
    return AppTypography(
      latinFamily: early ? latinFamily : other.latinFamily,
      arabicFamily: early ? arabicFamily : other.arabicFamily,
      fallback: early ? fallback : other.fallback,
      scale: scale + (other.scale - scale) * t,
      arabicLineHeightBoost:
          arabicLineHeightBoost +
          (other.arabicLineHeightBoost - arabicLineHeightBoost) * t,
    );
  }
}

class AppResolvedStyles {
  const AppResolvedStyles._(this._typography, this._arabic);

  final AppTypography _typography;
  final bool _arabic;

  TextStyle _of(TextStyle base) => _typography.adapt(base, arabic: _arabic);

  TextStyle get displayLarge => _of(AppTextStyles.displayLarge);
  TextStyle get displayMedium => _of(AppTextStyles.displayMedium);
  TextStyle get displaySmall => _of(AppTextStyles.displaySmall);
  TextStyle get headlineLarge => _of(AppTextStyles.headlineLarge);
  TextStyle get headlineMedium => _of(AppTextStyles.headlineMedium);
  TextStyle get headlineSmall => _of(AppTextStyles.headlineSmall);
  TextStyle get titleLarge => _of(AppTextStyles.titleLarge);
  TextStyle get titleMedium => _of(AppTextStyles.titleMedium);
  TextStyle get titleSmall => _of(AppTextStyles.titleSmall);
  TextStyle get bodyLarge => _of(AppTextStyles.bodyLarge);
  TextStyle get bodyMedium => _of(AppTextStyles.bodyMedium);
  TextStyle get bodySmall => _of(AppTextStyles.bodySmall);
  TextStyle get labelLarge => _of(AppTextStyles.labelLarge);
  TextStyle get labelMedium => _of(AppTextStyles.labelMedium);
  TextStyle get labelSmall => _of(AppTextStyles.labelSmall);
  TextStyle get caption => _of(AppTextStyles.caption);
  TextStyle get button => _of(AppTextStyles.button);
}

extension AppTypographyContext on BuildContext {
  AppResolvedStyles get textStyles {
    return AppTypography.of(this).styles(Localizations.maybeLocaleOf(this));
  }
}

abstract final class AppFonts {
  static final Map<String, Set<String>> _registered = <String, Set<String>>{};
  static final Map<String, Future<bool>> _pending = <String, Future<bool>>{};

  static bool isLoaded(String family) {
    return _registered[family]?.isNotEmpty ?? false;
  }

  static Future<bool> load(
    String family,
    List<String> assets, {
    AssetBundle? bundle,
  }) {
    final previous = _pending[family] ?? Future<bool>.value(false);
    final next = previous.then(
      (_) => _register(family, assets, bundle ?? rootBundle),
    );
    _pending[family] = next;
    next.whenComplete(() {
      if (identical(_pending[family], next)) {
        _pending.remove(family);
      }
    });
    return next;
  }

  static Future<List<String>> loadAll(
    Map<String, List<String>> families, {
    AssetBundle? bundle,
  }) async {
    final results = await Future.wait(
      families.entries.map((entry) async {
        final ok = await load(entry.key, entry.value, bundle: bundle);
        return ok ? entry.key : null;
      }),
    );
    return <String>[for (final family in results) ?family];
  }

  static Future<bool> _register(
    String family,
    List<String> assets,
    AssetBundle bundle,
  ) async {
    final done = _registered.putIfAbsent(family, () => <String>{});
    final fresh = assets.toSet().difference(done);
    if (fresh.isEmpty) {
      return done.isNotEmpty;
    }
    final loader = FontLoader(family);
    final added = <String>[];
    for (final asset in fresh) {
      try {
        final data = await bundle.load(asset);
        loader.addFont(Future<ByteData>.value(data));
        added.add(asset);
      } on Object {
        continue;
      }
    }
    if (added.isEmpty) {
      return done.isNotEmpty;
    }
    try {
      await loader.load();
    } on Object {
      return done.isNotEmpty;
    }
    done.addAll(added);
    return true;
  }

  @visibleForTesting
  static void reset() {
    _registered.clear();
    _pending.clear();
  }
}
