import 'package:flutter/material.dart';

import 'app_effects.dart';
import 'app_interaction.dart';
import 'app_palette.dart';
import 'app_shape.dart';
import 'app_theme.dart';
import 'app_typography.dart';

@immutable
class AppDesign {
  const AppDesign({
    this.primary,
    this.secondary,
    this.lightPalette,
    this.darkPalette,
    this.shape = const AppShape.rounded(),
    this.typography = const AppTypography(),
    this.lightEffects,
    this.darkEffects,
    this.interaction = const AppInteractionStyle(),
  });

  final Color? primary;
  final Color? secondary;
  final AppPalette? lightPalette;
  final AppPalette? darkPalette;
  final AppShape shape;
  final AppTypography typography;
  final AppEffects? lightEffects;
  final AppEffects? darkEffects;
  final AppInteractionStyle interaction;

  factory AppDesign.aurora() => AppDesign(
    primary: const Color(0xFF5754DB),
    secondary: const Color(0xFF1696AE),
    darkPalette: AppPalette.dark(
      primary: const Color(0xFF6159E1),
      secondary: const Color(0xFF1696AE),
    ),
  );

  factory AppDesign.ocean() => AppDesign(
    primary: const Color(0xFF1B70A1),
    secondary: const Color(0xFF27A7A0),
    darkPalette: AppPalette.dark(
      primary: const Color(0xFF0A79B2),
      secondary: const Color(0xFF27A7A0),
    ),
  );

  factory AppDesign.emerald() => AppDesign(
    primary: const Color(0xFF1E744F),
    secondary: const Color(0xFFCD9C1F),
    darkPalette: AppPalette.dark(
      primary: const Color(0xFF198257),
      secondary: const Color(0xFFCD9C1F),
    ),
  );

  factory AppDesign.sunset() => AppDesign(
    primary: const Color(0xFFB1511F),
    secondary: const Color(0xFFC65B93),
    darkPalette: AppPalette.dark(
      primary: const Color(0xFFC0510C),
      secondary: const Color(0xFFC65B93),
    ),
  );

  factory AppDesign.rose() => AppDesign(
    primary: const Color(0xFFC61E54),
    secondary: const Color(0xFF8F68CB),
    darkPalette: AppPalette.dark(
      primary: const Color(0xFFD12C5C),
      secondary: const Color(0xFF8F68CB),
    ),
  );

  factory AppDesign.graphite() => AppDesign(
    primary: const Color(0xFF3B4253),
    secondary: const Color(0xFF3991B7),
    darkPalette: AppPalette.dark(
      primary: const Color(0xFF9BA5B8),
      secondary: const Color(0xFF3991B7),
    ),
  );

  ThemeData light({Locale? locale}) {
    return AppTheme.light(
      primary: primary,
      secondary: secondary,
      palette: lightPalette,
      shape: shape,
      typography: typography,
      effects: lightEffects,
      interaction: interaction,
      locale: locale,
    );
  }

  ThemeData dark({Locale? locale}) {
    return AppTheme.dark(
      primary: primary,
      secondary: secondary,
      palette: darkPalette,
      shape: shape,
      typography: typography,
      effects: darkEffects,
      interaction: interaction,
      locale: locale,
    );
  }

  ThemeData attach(ThemeData base) {
    final dark = base.brightness == Brightness.dark;
    final seed = primary ?? base.colorScheme.primary;
    final accent = secondary ?? base.colorScheme.secondary;
    final palette =
        (dark ? darkPalette : lightPalette) ??
        (dark
            ? AppPalette.dark(primary: seed, secondary: accent)
            : AppPalette.light(primary: seed, secondary: accent));
    final effects =
        (dark ? darkEffects : lightEffects) ?? AppEffects.from(palette);
    final merged = Map.of(base.extensions);
    merged[palette.type] = palette;
    merged[effects.type] = effects;
    merged[shape.type] = shape;
    merged[typography.type] = typography;
    merged[interaction.type] = interaction;
    return base.copyWith(extensions: merged.values);
  }

  AppDesign copyWith({
    Color? primary,
    Color? secondary,
    AppPalette? lightPalette,
    AppPalette? darkPalette,
    AppShape? shape,
    AppTypography? typography,
    AppEffects? lightEffects,
    AppEffects? darkEffects,
    AppInteractionStyle? interaction,
  }) {
    return AppDesign(
      primary: primary ?? this.primary,
      secondary: secondary ?? this.secondary,
      lightPalette: lightPalette ?? this.lightPalette,
      darkPalette: darkPalette ?? this.darkPalette,
      shape: shape ?? this.shape,
      typography: typography ?? this.typography,
      lightEffects: lightEffects ?? this.lightEffects,
      darkEffects: darkEffects ?? this.darkEffects,
      interaction: interaction ?? this.interaction,
    );
  }
}
