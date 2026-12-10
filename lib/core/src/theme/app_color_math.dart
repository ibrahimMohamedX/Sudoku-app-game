import 'dart:math' as math;

import 'package:flutter/foundation.dart' show immutable;
import 'package:flutter/painting.dart';

@immutable
class AppLch {
  const AppLch(this.l, this.c, this.h);

  final double l;
  final double c;
  final double h;
}

abstract final class AppColorMath {
  static double _linear(double value) {
    return value <= 0.04045
        ? value / 12.92
        : math.pow((value + 0.055) / 1.055, 2.4).toDouble();
  }

  static double _gamma(double value) {
    final v = value.clamp(0.0, 1.0).toDouble();
    return v <= 0.0031308
        ? 12.92 * v
        : 1.055 * math.pow(v, 1 / 2.4).toDouble() - 0.055;
  }

  static double _cbrt(double x) {
    return x < 0
        ? -math.pow(-x, 1 / 3).toDouble()
        : math.pow(x, 1 / 3).toDouble();
  }

  static (double, double, double) toOklab(Color color) {
    final r = _linear(color.r);
    final g = _linear(color.g);
    final b = _linear(color.b);
    final l = _cbrt(0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b);
    final m = _cbrt(0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b);
    final s = _cbrt(0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b);
    return (
      0.2104542553 * l + 0.7936177850 * m - 0.0040720468 * s,
      1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * s,
      0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * s,
    );
  }

  static (double, double, double) _linearRgb(double l, double a, double b) {
    final lp = l + 0.3963377774 * a + 0.2158037573 * b;
    final mp = l - 0.1055613458 * a - 0.0638541728 * b;
    final sp = l - 0.0894841775 * a - 1.2914855480 * b;
    final l3 = lp * lp * lp;
    final m3 = mp * mp * mp;
    final s3 = sp * sp * sp;
    return (
      4.0767416621 * l3 - 3.3077115913 * m3 + 0.2309699292 * s3,
      -1.2684380046 * l3 + 2.6097574011 * m3 - 0.3413193965 * s3,
      -0.0041960863 * l3 - 0.7034186147 * m3 + 1.7076147010 * s3,
    );
  }

  static Color fromOklab(double l, double a, double b, [double alpha = 1]) {
    final rgb = _linearRgb(l, a, b);
    return Color.from(
      alpha: alpha,
      red: _gamma(rgb.$1),
      green: _gamma(rgb.$2),
      blue: _gamma(rgb.$3),
    );
  }

  static Color oklch(double l, double c, double h, [double alpha = 1]) {
    final radians = h * math.pi / 180;
    final cosine = math.cos(radians);
    final sine = math.sin(radians);
    var chroma = c;
    for (var i = 0; i < 12; i++) {
      final rgb = _linearRgb(l, chroma * cosine, chroma * sine);
      final inGamut =
          rgb.$1 >= -0.0001 &&
          rgb.$1 <= 1.0001 &&
          rgb.$2 >= -0.0001 &&
          rgb.$2 <= 1.0001 &&
          rgb.$3 >= -0.0001 &&
          rgb.$3 <= 1.0001;
      if (inGamut) {
        break;
      }
      chroma *= 0.88;
    }
    return fromOklab(l, chroma * cosine, chroma * sine, alpha);
  }

  static AppLch lch(Color color) {
    final lab = toOklab(color);
    final hue = math.atan2(lab.$3, lab.$2) * 180 / math.pi;
    return AppLch(
      lab.$1,
      math.sqrt(lab.$2 * lab.$2 + lab.$3 * lab.$3),
      (hue % 360 + 360) % 360,
    );
  }

  static Color mix(Color a, Color b, double t) {
    if (t <= 0) {
      return a;
    }
    if (t >= 1) {
      return b;
    }
    final first = toOklab(a);
    final second = toOklab(b);
    return fromOklab(
      first.$1 + (second.$1 - first.$1) * t,
      first.$2 + (second.$2 - first.$2) * t,
      first.$3 + (second.$3 - first.$3) * t,
      a.a + (b.a - a.a) * t,
    );
  }

  static Color adjust(
    Color color, {
    double lightness = 0,
    double chroma = 0,
    double hue = 0,
  }) {
    final base = lch(color);
    return oklch(
      (base.l + lightness).clamp(0.0, 1.0).toDouble(),
      math.max(0, base.c + chroma),
      base.h + hue,
      color.a,
    );
  }

  static List<Color> blend(List<Color> anchors, {int steps = 7}) {
    if (anchors.length < 2 || steps < 2) {
      return List<Color>.of(anchors);
    }
    final result = <Color>[];
    for (var i = 0; i < steps; i++) {
      final position = i / (steps - 1) * (anchors.length - 1);
      final index = position.floor().clamp(0, anchors.length - 2);
      result.add(mix(anchors[index], anchors[index + 1], position - index));
    }
    return result;
  }

  static LinearGradient linear(
    List<Color> anchors, {
    AlignmentGeometry begin = Alignment.topLeft,
    AlignmentGeometry end = Alignment.bottomRight,
    int steps = 7,
  }) {
    final colors = blend(anchors, steps: steps);
    return LinearGradient(
      begin: begin,
      end: end,
      colors: colors,
      stops: <double>[
        for (var i = 0; i < colors.length; i++) i / (colors.length - 1),
      ],
    );
  }

  static double contrast(Color a, Color b) {
    final first = a.computeLuminance();
    final second = b.computeLuminance();
    final lighter = first > second ? first : second;
    final darker = first > second ? second : first;
    return (lighter + 0.05) / (darker + 0.05);
  }

  static Color ensureLightness(
    Color color,
    List<Color> against,
    double ratio, {
    required bool darken,
  }) {
    final base = lch(color);
    var lightness = base.l;
    var result = color;
    for (var i = 0; i < 40; i++) {
      if (against.every((other) => contrast(result, other) >= ratio)) {
        break;
      }
      lightness = (lightness + (darken ? -0.02 : 0.02))
          .clamp(0.0, 1.0)
          .toDouble();
      result = oklch(lightness, base.c, base.h, color.a);
    }
    return result;
  }
}
