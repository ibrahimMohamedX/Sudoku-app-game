import 'package:flutter/material.dart';

import 'app_color_math.dart';
import 'app_palette.dart';

@immutable
class AppEffects extends ThemeExtension<AppEffects> {
  const AppEffects({
    required this.brandGradient,
    required this.brandSoftGradient,
    required this.surfaceGradient,
    required this.glassFill,
    required this.glassBorder,
    required this.focusRing,
    required this.heroGradient,
    required this.accentGradient,
    required this.successGradient,
    required this.warningGradient,
    required this.dangerGradient,
    required this.infoGradient,
    required this.rimGradient,
    required this.auroraColors,
    required this.categorical,
    required this.glow,
    required this.sheen,
  });

  final LinearGradient brandGradient;
  final LinearGradient brandSoftGradient;
  final LinearGradient surfaceGradient;
  final Color glassFill;
  final Color glassBorder;
  final List<BoxShadow> focusRing;
  final LinearGradient heroGradient;
  final LinearGradient accentGradient;
  final LinearGradient successGradient;
  final LinearGradient warningGradient;
  final LinearGradient dangerGradient;
  final LinearGradient infoGradient;
  final LinearGradient rimGradient;
  final List<Color> auroraColors;
  final List<Color> categorical;
  final Color glow;
  final Color sheen;

  static AppEffects? _cached;
  static AppPalette? _lastPalette;

  factory AppEffects.from(AppPalette palette) {
    final isDark = palette.isDark;
    final base = AppColorMath.lch(palette.primary);
    final hue = base.c >= 0.03 ? base.h : 265.0;

    LinearGradient vertical(
      Color color, {
      double lift = 0.035,
      double sink = 0.04,
    }) {
      return AppColorMath.linear(
        <Color>[
          AppColorMath.adjust(color, lightness: lift, hue: -6),
          AppColorMath.adjust(color, lightness: -sink, hue: 10),
        ],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        steps: 5,
      );
    }

    final accent = palette.primary;
    final hero = AppColorMath.linear(
      <Color>[
        AppColorMath.adjust(accent, lightness: 0.035, hue: -8),
        accent,
        AppColorMath.adjust(accent, lightness: -0.03, chroma: 0.015, hue: 24),
      ],
      begin: AlignmentDirectional.topStart,
      end: AlignmentDirectional.bottomEnd,
    );
    final partner = palette.secondary;
    final accentGradient = AppColorMath.linear(
      <Color>[
        AppColorMath.adjust(partner, lightness: 0.05, hue: -8),
        partner,
        AppColorMath.adjust(partner, lightness: -0.02, hue: 40),
      ],
      begin: AlignmentDirectional.topStart,
      end: AlignmentDirectional.bottomEnd,
    );
    final softTint = Color.alphaBlend(
      partner.withValues(alpha: isDark ? 0.14 : 0.08),
      palette.surface,
    );
    final soft = AppColorMath.linear(
      <Color>[palette.primaryContainer, softTint, palette.surface],
      begin: AlignmentDirectional.topStart,
      end: AlignmentDirectional.bottomEnd,
      steps: 6,
    );
    final surfaceGradient = AppColorMath.linear(
      <Color>[
        palette.surfaceRaised,
        AppColorMath.mix(palette.surfaceRaised, palette.surface, 0.6),
        palette.surface,
      ],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      steps: 4,
    );
    final aurora = <Color>[
      AppColorMath.oklch(isDark ? 0.55 : 0.70, 0.19, hue),
      AppColorMath.oklch(isDark ? 0.55 : 0.78, 0.13, hue + 140),
      AppColorMath.oklch(isDark ? 0.50 : 0.76, 0.17, hue + 55),
      AppColorMath.oklch(isDark ? 0.52 : 0.74, 0.15, hue - 45),
    ];
    final categorical = <Color>[
      for (var i = 0; i < 8; i++)
        AppColorMath.oklch(isDark ? 0.72 : 0.56, 0.13, hue + i * 45),
    ];
    return AppEffects(
      brandGradient: vertical(accent),
      brandSoftGradient: soft,
      surfaceGradient: surfaceGradient,
      glassFill: palette.surface.withValues(alpha: isDark ? 0.55 : 0.62),
      glassBorder: Colors.white.withValues(alpha: isDark ? 0.14 : 0.72),
      focusRing: <BoxShadow>[
        BoxShadow(
          color: palette.accent.withValues(alpha: 0.30),
          spreadRadius: 3,
          blurRadius: 0,
        ),
      ],
      heroGradient: hero,
      accentGradient: accentGradient,
      successGradient: vertical(palette.success.main, lift: 0.03, sink: 0.035),
      warningGradient: vertical(palette.warning.main, lift: 0.03, sink: 0.035),
      dangerGradient: vertical(palette.danger.main, lift: 0.03, sink: 0.035),
      infoGradient: vertical(palette.info.main, lift: 0.03, sink: 0.035),
      rimGradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: isDark
            ? <Color>[
                Colors.white.withValues(alpha: 0.16),
                Colors.white.withValues(alpha: 0.03),
              ]
            : <Color>[
                Colors.white,
                palette.borderStrong.withValues(alpha: 0.55),
              ],
      ),
      auroraColors: aurora,
      categorical: categorical,
      glow: palette.primary.withValues(alpha: isDark ? 0.45 : 0.36),
      sheen: Colors.white.withValues(alpha: isDark ? 0.18 : 0.30),
    );
  }

  List<BoxShadow> glowShadows(Color color, {double intensity = 1}) {
    return <BoxShadow>[
      BoxShadow(
        color: color.withValues(alpha: 0.28 * intensity),
        blurRadius: 18,
        offset: const Offset(0, 8),
        spreadRadius: -2,
      ),
      BoxShadow(
        color: color.withValues(alpha: 0.15 * intensity),
        blurRadius: 4,
        offset: const Offset(0, 1),
      ),
    ];
  }

  Color categoricalColor(Object key) {
    var hash = 7;
    for (final unit in key.toString().codeUnits) {
      hash = (hash * 31 + unit) & 0x7fffffff;
    }
    return categorical[hash % categorical.length];
  }

  static AppEffects of(BuildContext context) {
    final extension = Theme.of(context).extension<AppEffects>();
    if (extension != null) {
      return extension;
    }
    final palette = AppPalette.of(context);
    final cached = _cached;
    if (cached != null && identical(_lastPalette, palette)) {
      return cached;
    }
    final built = AppEffects.from(palette);
    _lastPalette = palette;
    _cached = built;
    return built;
  }

  @override
  AppEffects copyWith({
    LinearGradient? brandGradient,
    LinearGradient? brandSoftGradient,
    LinearGradient? surfaceGradient,
    Color? glassFill,
    Color? glassBorder,
    List<BoxShadow>? focusRing,
    LinearGradient? heroGradient,
    LinearGradient? accentGradient,
    LinearGradient? successGradient,
    LinearGradient? warningGradient,
    LinearGradient? dangerGradient,
    LinearGradient? infoGradient,
    LinearGradient? rimGradient,
    List<Color>? auroraColors,
    List<Color>? categorical,
    Color? glow,
    Color? sheen,
  }) {
    return AppEffects(
      brandGradient: brandGradient ?? this.brandGradient,
      brandSoftGradient: brandSoftGradient ?? this.brandSoftGradient,
      surfaceGradient: surfaceGradient ?? this.surfaceGradient,
      glassFill: glassFill ?? this.glassFill,
      glassBorder: glassBorder ?? this.glassBorder,
      focusRing: focusRing ?? this.focusRing,
      heroGradient: heroGradient ?? this.heroGradient,
      accentGradient: accentGradient ?? this.accentGradient,
      successGradient: successGradient ?? this.successGradient,
      warningGradient: warningGradient ?? this.warningGradient,
      dangerGradient: dangerGradient ?? this.dangerGradient,
      infoGradient: infoGradient ?? this.infoGradient,
      rimGradient: rimGradient ?? this.rimGradient,
      auroraColors: auroraColors ?? this.auroraColors,
      categorical: categorical ?? this.categorical,
      glow: glow ?? this.glow,
      sheen: sheen ?? this.sheen,
    );
  }

  static LinearGradient _gradient(
    LinearGradient a,
    LinearGradient b,
    double t,
  ) {
    return LinearGradient.lerp(a, b, t) ?? a;
  }

  static List<Color> _colors(List<Color> a, List<Color> b, double t) {
    if (a.length != b.length) {
      return t < 0.5 ? a : b;
    }
    return <Color>[
      for (var i = 0; i < a.length; i++) Color.lerp(a[i], b[i], t) ?? a[i],
    ];
  }

  @override
  AppEffects lerp(ThemeExtension<AppEffects>? other, double t) {
    if (other is! AppEffects) {
      return this;
    }
    return AppEffects(
      brandGradient: _gradient(brandGradient, other.brandGradient, t),
      brandSoftGradient: _gradient(
        brandSoftGradient,
        other.brandSoftGradient,
        t,
      ),
      surfaceGradient: _gradient(surfaceGradient, other.surfaceGradient, t),
      glassFill: Color.lerp(glassFill, other.glassFill, t) ?? glassFill,
      glassBorder: Color.lerp(glassBorder, other.glassBorder, t) ?? glassBorder,
      focusRing: BoxShadow.lerpList(focusRing, other.focusRing, t) ?? focusRing,
      heroGradient: _gradient(heroGradient, other.heroGradient, t),
      accentGradient: _gradient(accentGradient, other.accentGradient, t),
      successGradient: _gradient(successGradient, other.successGradient, t),
      warningGradient: _gradient(warningGradient, other.warningGradient, t),
      dangerGradient: _gradient(dangerGradient, other.dangerGradient, t),
      infoGradient: _gradient(infoGradient, other.infoGradient, t),
      rimGradient: _gradient(rimGradient, other.rimGradient, t),
      auroraColors: _colors(auroraColors, other.auroraColors, t),
      categorical: _colors(categorical, other.categorical, t),
      glow: Color.lerp(glow, other.glow, t) ?? glow,
      sheen: Color.lerp(sheen, other.sheen, t) ?? sheen,
    );
  }
}

extension AppEffectsContext on BuildContext {
  AppEffects get effects => AppEffects.of(this);
}
