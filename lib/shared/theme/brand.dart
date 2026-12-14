import 'package:flutter/material.dart';

/// The app's colour and depth language, taken from the shipped app icon
/// (assets/imgs/logo.png): a saturated royal blue that falls into indigo and
/// violet, with a glossy white highlight, a sparkle yellow and a pencil
/// orange-red. The icon stays the brand; these are its values pulled into the
/// interface so the chrome feels like the same family.
@immutable
abstract final class Brand {
  // Sampled from the icon.
  static const Color blue = Color(0xFF0375FD);
  static const Color cyan = Color(0xFF28D0FD);
  static const Color indigo = Color(0xFF1E12C8);
  static const Color violet = Color(0xFF6E00F0);
  static const Color navy = Color(0xFF000054);
  static const Color yellow = Color(0xFFFAC600);
  static const Color orange = Color(0xFFE63C00);

  // Neutral ink and paper for text and the board.
  static const Color ink = Color(0xFF0B1145);
  static const Color inkSoft = Color(0xFF5A6091);
  static const Color paper = Color(0xFFFFFFFF);
  static const Color hairline = Color(0xFFD9E1F7);
  static const Color canvasTop = Color(0xFFE9EEFF);
  static const Color canvasBottom = Color(0xFFDCE4FF);
  static const Color success = Color(0xFF00A878);
  static const Color error = Color(0xFFE5341C);

  // Dark counterparts, derived from the same hues rather than picked apart.
  static const Color inkDark = Color(0xFF04061F);
  static const Color surfaceDark = Color(0xFF10173F);
  static const Color paperDark = Color(0xFF131A45);
  static const Color hairlineDark = Color(0xFF2A3468);
  static const Color textDark = Color(0xFFF2F5FF);
  static const Color textDarkSoft = Color(0xFF98A2D6);

  /// The one gradient. Used for the chrome: header bar, the primary action,
  /// the result emblem, the active key.
  static const LinearGradient sweep = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: <Color>[blue, indigo, violet],
    stops: <double>[0.0, 0.55, 1.0],
  );

  /// A deeper cut of the same sweep, for surfaces that sit under white text
  /// and need more contrast.
  static const LinearGradient sweepDeep = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: <Color>[indigo, navy, violet],
    stops: <double>[0.0, 0.6, 1.0],
  );

  /// The icon's gloss: a soft white sheen across the top edge.
  static const LinearGradient sheen = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: <Color>[Color(0x33FFFFFF), Color(0x00FFFFFF)],
  );

  /// The single depth treatment: a soft ambient shadow plus a short solid lip
  /// in the deep tone, which is what gives the icon its weight.
  static List<BoxShadow> depth([Color deep = indigo]) {
    return <BoxShadow>[
      BoxShadow(
        color: deep.withValues(alpha: 0.18),
        blurRadius: 20,
        offset: const Offset(0, 10),
      ),
      BoxShadow(
        color: deep.withValues(alpha: 0.28),
        blurRadius: 0,
        offset: const Offset(0, 3),
      ),
    ];
  }

  /// Quieter depth for small white surfaces.
  static List<BoxShadow> lift([Color tint = ink]) {
    return <BoxShadow>[
      BoxShadow(
        color: tint.withValues(alpha: 0.10),
        blurRadius: 14,
        offset: const Offset(0, 6),
      ),
    ];
  }

  static Color hairlineFor(bool isDark) => isDark ? hairlineDark : hairline;

  static Color inkFor(bool isDark) => isDark ? textDark : ink;

  static Color softInkFor(bool isDark) => isDark ? textDarkSoft : inkSoft;
}

/// Radii, type and motion in one place so screens stop inventing their own.
abstract final class BrandShape {
  static const double rSm = 14;
  static const double rMd = 18;
  static const double rLg = 24;
  static const double rXl = 30;
}

abstract final class BrandType {
  static const double display = 34;
  static const double title = 24;
  static const double subtitle = 17;
  static const double body = 15;
  static const double label = 13;
  static const double micro = 11;
}

abstract final class BrandMotion {
  static const Duration fast = Duration(milliseconds: 120);
  static const Duration base = Duration(milliseconds: 180);
  static const Duration slow = Duration(milliseconds: 250);
  static const Duration page = Duration(milliseconds: 320);
  static const Curve enter = Curves.easeOutCubic;
  static const Curve exit = Curves.easeInCubic;
}
