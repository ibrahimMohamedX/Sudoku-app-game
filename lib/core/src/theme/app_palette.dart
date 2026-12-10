import 'package:flutter/material.dart';

import 'app_color_math.dart';
import 'app_colors.dart';

enum AppStatus { success, warning, danger, info }

@immutable
class AppStatusColors {
  const AppStatusColors({
    required this.main,
    required this.onMain,
    required this.container,
    required this.onContainer,
  });

  final Color main;
  final Color onMain;
  final Color container;
  final Color onContainer;

  static AppStatusColors lerp(AppStatusColors a, AppStatusColors b, double t) {
    return AppStatusColors(
      main: Color.lerp(a.main, b.main, t) ?? a.main,
      onMain: Color.lerp(a.onMain, b.onMain, t) ?? a.onMain,
      container: Color.lerp(a.container, b.container, t) ?? a.container,
      onContainer: Color.lerp(a.onContainer, b.onContainer, t) ?? a.onContainer,
    );
  }
}

@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.brightness,
    required this.background,
    required this.surface,
    required this.surfaceRaised,
    required this.surfaceSunken,
    required this.border,
    required this.borderStrong,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.primary,
    required this.onPrimary,
    required this.accent,
    required this.primaryContainer,
    required this.onPrimaryContainer,
    required this.secondary,
    required this.onSecondary,
    required this.scrim,
    required this.skeletonBase,
    required this.skeletonHighlight,
    required this.success,
    required this.warning,
    required this.danger,
    required this.info,
    required this.shadowLow,
    required this.shadowMedium,
    required this.shadowHigh,
  });

  final Brightness brightness;
  final Color background;
  final Color surface;
  final Color surfaceRaised;
  final Color surfaceSunken;
  final Color border;
  final Color borderStrong;
  final Color textPrimary;
  final Color textSecondary;
  final Color textTertiary;
  final Color primary;
  final Color onPrimary;
  final Color accent;
  final Color primaryContainer;
  final Color onPrimaryContainer;
  final Color secondary;
  final Color onSecondary;
  final Color scrim;
  final Color skeletonBase;
  final Color skeletonHighlight;
  final AppStatusColors success;
  final AppStatusColors warning;
  final AppStatusColors danger;
  final AppStatusColors info;
  final List<BoxShadow> shadowLow;
  final List<BoxShadow> shadowMedium;
  final List<BoxShadow> shadowHigh;

  bool get isDark => brightness == Brightness.dark;

  Color get inputBorder {
    return Color.alphaBlend(textTertiary.withValues(alpha: 0.7), surface);
  }

  AppStatusColors status(AppStatus kind) {
    return switch (kind) {
      AppStatus.success => success,
      AppStatus.warning => warning,
      AppStatus.danger => danger,
      AppStatus.info => info,
    };
  }

  static AppPalette of(BuildContext context) {
    final theme = Theme.of(context);
    final extension = theme.extension<AppPalette>();
    if (extension != null) {
      return extension;
    }
    return theme.brightness == Brightness.dark ? _fallbackDark : _fallbackLight;
  }

  static final AppPalette _fallbackLight = AppPalette.light();
  static final AppPalette _fallbackDark = AppPalette.dark();

  static AppPalette light({Color? primary, Color? secondary}) {
    return _build(
      Brightness.light,
      primary ?? AppColors.primary,
      secondary ?? AppColors.secondary,
    );
  }

  static AppPalette dark({Color? primary, Color? secondary}) {
    return _build(
      Brightness.dark,
      primary ?? AppColors.primaryDark,
      secondary ?? AppColors.secondary,
    );
  }

  static AppPalette _build(
    Brightness brightness,
    Color primary,
    Color secondary,
  ) {
    final isLight = brightness == Brightness.light;
    final tone = AppColorMath.lch(primary);
    final hue = tone.c >= 0.03 ? tone.h : 265.0;
    Color neutral(double l, double c) => AppColorMath.oklch(l, c, hue);

    final Color background;
    final Color surface;
    final Color raised;
    final Color sunken;
    final Color border;
    final Color borderStrong;
    final Color textPrimary;
    final Color textSecondary;
    final Color textTertiary;
    if (isLight) {
      background = neutral(0.972, 0.006);
      surface = const Color(0xFFFFFFFF);
      raised = const Color(0xFFFFFFFF);
      sunken = neutral(0.950, 0.010);
      border = neutral(0.915, 0.012);
      borderStrong = neutral(0.86, 0.016);
      textPrimary = neutral(0.22, 0.030);
      final floor = <Color>[background, surface, sunken];
      textSecondary = AppColorMath.ensureLightness(
        neutral(0.44, 0.026),
        floor,
        4.5,
        darken: true,
      );
      textTertiary = AppColorMath.ensureLightness(
        neutral(0.50, 0.022),
        floor,
        4.5,
        darken: true,
      );
    } else {
      background = neutral(0.155, 0.022);
      surface = neutral(0.20, 0.024);
      raised = neutral(0.245, 0.026);
      sunken = neutral(0.13, 0.020);
      border = neutral(0.30, 0.026);
      borderStrong = neutral(0.38, 0.028);
      textPrimary = neutral(0.965, 0.010);
      final floor = <Color>[background, surface, raised];
      textSecondary = AppColorMath.ensureLightness(
        neutral(0.80, 0.018),
        floor,
        4.5,
        darken: false,
      );
      textTertiary = AppColorMath.ensureLightness(
        neutral(0.70, 0.016),
        floor,
        4.5,
        darken: false,
      );
    }

    final accent = AppColorMath.ensureLightness(
      primary,
      <Color>[surface],
      4.5,
      darken: isLight,
    );
    final primaryContainer = Color.alphaBlend(
      accent.withValues(alpha: isLight ? 0.14 : 0.26),
      surface,
    );
    final secondaryOnSurface = AppColorMath.ensureLightness(
      secondary,
      <Color>[surface],
      3,
      darken: isLight,
    );

    AppStatusColors status(
      double statusHue, {
      double lightMain = 0.55,
      bool strict = true,
    }) {
      final rawMain = AppColorMath.oklch(
        isLight ? lightMain : 0.80,
        0.14,
        statusHue,
      );
      final main = strict
          ? AppColorMath.ensureLightness(
              rawMain,
              <Color>[surface],
              4.5,
              darken: isLight,
            )
          : rawMain;
      final container = isLight
          ? AppColorMath.oklch(0.95, 0.035, statusHue)
          : AppColorMath.oklch(0.30, 0.065, statusHue);
      final onContainer = AppColorMath.ensureLightness(
        isLight
            ? AppColorMath.oklch(0.38, 0.09, statusHue)
            : AppColorMath.oklch(0.90, 0.07, statusHue),
        <Color>[container],
        4.5,
        darken: isLight,
      );
      return AppStatusColors(
        main: main,
        onMain: _onColor(main),
        container: container,
        onContainer: onContainer,
      );
    }

    final ink = isLight
        ? AppColorMath.oklch(0.25, 0.05, hue)
        : AppColorMath.oklch(0.04, 0.02, hue);
    BoxShadow layer(
      double lightAlpha,
      double darkAlpha,
      double blur,
      double dy, [
      double spread = 0,
    ]) {
      return BoxShadow(
        color: ink.withValues(alpha: isLight ? lightAlpha : darkAlpha),
        blurRadius: blur,
        offset: Offset(0, dy),
        spreadRadius: spread,
      );
    }

    return AppPalette(
      brightness: brightness,
      background: background,
      surface: surface,
      surfaceRaised: raised,
      surfaceSunken: sunken,
      border: border,
      borderStrong: borderStrong,
      textPrimary: textPrimary,
      textSecondary: textSecondary,
      textTertiary: textTertiary,
      primary: primary,
      onPrimary: _onColor(primary),
      accent: accent,
      primaryContainer: primaryContainer,
      onPrimaryContainer: AppColorMath.ensureLightness(
        accent,
        <Color>[primaryContainer],
        4.5,
        darken: isLight,
      ),
      secondary: secondaryOnSurface,
      onSecondary: _onColor(secondaryOnSurface),
      scrim: ink.withValues(alpha: isLight ? 0.36 : 0.60),
      skeletonBase: isLight ? neutral(0.93, 0.010) : neutral(0.25, 0.024),
      skeletonHighlight: isLight ? neutral(0.975, 0.006) : neutral(0.31, 0.028),
      success: status(158),
      warning: status(72, lightMain: 0.60, strict: false),
      danger: status(25),
      info: status(235, strict: false),
      shadowLow: <BoxShadow>[layer(0.06, 0.35, 3, 1), layer(0.05, 0.30, 8, 2)],
      shadowMedium: <BoxShadow>[
        layer(0.05, 0.30, 2, 1),
        layer(0.09, 0.40, 16, 6),
        layer(0.07, 0.30, 28, 12, -6),
      ],
      shadowHigh: <BoxShadow>[
        layer(0.06, 0.35, 4, 2),
        layer(0.12, 0.50, 24, 10),
        layer(0.14, 0.50, 48, 24, -10),
      ],
    );
  }

  static double contrastRatio(Color a, Color b) {
    final first = a.computeLuminance();
    final second = b.computeLuminance();
    final lighter = first > second ? first : second;
    final darker = first > second ? second : first;
    return (lighter + 0.05) / (darker + 0.05);
  }

  static Color _onColor(Color background) {
    const light = Color(0xFFFFFFFF);
    const dark = Color(0xFF0B1220);
    const darkest = Color(0xFF000000);
    final onLight = contrastRatio(light, background);
    final onDark = contrastRatio(dark, background);
    final best = onLight >= onDark ? light : dark;
    if (contrastRatio(best, background) >= 4.5) {
      return best;
    }
    return onLight >= contrastRatio(darkest, background) ? light : darkest;
  }

  static Color _mix(Color a, Color b, double t) => AppColorMath.mix(a, b, t);

  @override
  AppPalette copyWith({
    Brightness? brightness,
    Color? background,
    Color? surface,
    Color? surfaceRaised,
    Color? surfaceSunken,
    Color? border,
    Color? borderStrong,
    Color? textPrimary,
    Color? textSecondary,
    Color? textTertiary,
    Color? primary,
    Color? onPrimary,
    Color? accent,
    Color? primaryContainer,
    Color? onPrimaryContainer,
    Color? secondary,
    Color? onSecondary,
    Color? scrim,
    Color? skeletonBase,
    Color? skeletonHighlight,
    AppStatusColors? success,
    AppStatusColors? warning,
    AppStatusColors? danger,
    AppStatusColors? info,
    List<BoxShadow>? shadowLow,
    List<BoxShadow>? shadowMedium,
    List<BoxShadow>? shadowHigh,
  }) {
    return AppPalette(
      brightness: brightness ?? this.brightness,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceRaised: surfaceRaised ?? this.surfaceRaised,
      surfaceSunken: surfaceSunken ?? this.surfaceSunken,
      border: border ?? this.border,
      borderStrong: borderStrong ?? this.borderStrong,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textTertiary: textTertiary ?? this.textTertiary,
      primary: primary ?? this.primary,
      onPrimary: onPrimary ?? this.onPrimary,
      accent: accent ?? this.accent,
      primaryContainer: primaryContainer ?? this.primaryContainer,
      onPrimaryContainer: onPrimaryContainer ?? this.onPrimaryContainer,
      secondary: secondary ?? this.secondary,
      onSecondary: onSecondary ?? this.onSecondary,
      scrim: scrim ?? this.scrim,
      skeletonBase: skeletonBase ?? this.skeletonBase,
      skeletonHighlight: skeletonHighlight ?? this.skeletonHighlight,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      danger: danger ?? this.danger,
      info: info ?? this.info,
      shadowLow: shadowLow ?? this.shadowLow,
      shadowMedium: shadowMedium ?? this.shadowMedium,
      shadowHigh: shadowHigh ?? this.shadowHigh,
    );
  }

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) {
      return this;
    }
    return AppPalette(
      brightness: t < 0.5 ? brightness : other.brightness,
      background: _mix(background, other.background, t),
      surface: _mix(surface, other.surface, t),
      surfaceRaised: _mix(surfaceRaised, other.surfaceRaised, t),
      surfaceSunken: _mix(surfaceSunken, other.surfaceSunken, t),
      border: _mix(border, other.border, t),
      borderStrong: _mix(borderStrong, other.borderStrong, t),
      textPrimary: _mix(textPrimary, other.textPrimary, t),
      textSecondary: _mix(textSecondary, other.textSecondary, t),
      textTertiary: _mix(textTertiary, other.textTertiary, t),
      primary: _mix(primary, other.primary, t),
      onPrimary: _mix(onPrimary, other.onPrimary, t),
      accent: _mix(accent, other.accent, t),
      primaryContainer: _mix(primaryContainer, other.primaryContainer, t),
      onPrimaryContainer: _mix(onPrimaryContainer, other.onPrimaryContainer, t),
      secondary: _mix(secondary, other.secondary, t),
      onSecondary: _mix(onSecondary, other.onSecondary, t),
      scrim: _mix(scrim, other.scrim, t),
      skeletonBase: _mix(skeletonBase, other.skeletonBase, t),
      skeletonHighlight: _mix(skeletonHighlight, other.skeletonHighlight, t),
      success: AppStatusColors.lerp(success, other.success, t),
      warning: AppStatusColors.lerp(warning, other.warning, t),
      danger: AppStatusColors.lerp(danger, other.danger, t),
      info: AppStatusColors.lerp(info, other.info, t),
      shadowLow: BoxShadow.lerpList(shadowLow, other.shadowLow, t) ?? shadowLow,
      shadowMedium:
          BoxShadow.lerpList(shadowMedium, other.shadowMedium, t) ??
          shadowMedium,
      shadowHigh:
          BoxShadow.lerpList(shadowHigh, other.shadowHigh, t) ?? shadowHigh,
    );
  }
}

extension AppPaletteContext on BuildContext {
  AppPalette get palette => AppPalette.of(this);
}
