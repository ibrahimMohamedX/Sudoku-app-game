import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../../theme/theme.dart';
import 'app_surface.dart';

enum AppCardVariant { elevated, outlined, filled, soft, gradient, glass }

class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.variant = AppCardVariant.outlined,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
    this.margin,
    this.radius,
    this.color,
    this.gradient,
    this.semanticLabel,
    this.selected,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final AppCardVariant variant;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final double? radius;
  final Color? color;
  final Gradient? gradient;
  final String? semanticLabel;
  final bool? selected;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final effects = context.effects;
    final interactive = onTap != null || onLongPress != null;
    final borderRadius = radius == null
        ? context.shape.cardRadius
        : BorderRadius.circular(radius!);
    Color? fill;
    Color? outline;
    Color? hoverOutline;
    Gradient? edge;
    List<BoxShadow>? shadows;
    List<BoxShadow>? hoverShadows;
    Gradient? fillGradient;
    Color? overlay;
    var lift = 0.0;
    switch (variant) {
      case AppCardVariant.elevated:
        fill = color ?? palette.surfaceRaised;
        fillGradient = color == null ? effects.surfaceGradient : null;
        shadows = palette.shadowMedium;
        hoverShadows = palette.shadowHigh;
        edge = effects.rimGradient;
        lift = interactive ? 2 : 0;
      case AppCardVariant.outlined:
        fill = color ?? palette.surface;
        outline = palette.border;
        hoverOutline = interactive ? palette.borderStrong : null;
        shadows = interactive ? palette.shadowLow : null;
        hoverShadows = interactive ? palette.shadowMedium : null;
        lift = interactive ? 1.5 : 0;
      case AppCardVariant.filled:
        fill = color ?? palette.surfaceSunken;
      case AppCardVariant.soft:
        fill = palette.primaryContainer;
        fillGradient = gradient ?? effects.brandSoftGradient;
        edge = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            palette.accent.withValues(alpha: 0.32),
            palette.accent.withValues(alpha: 0.10),
          ],
        );
      case AppCardVariant.glass:
        fill = color ?? effects.glassFill;
        edge = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            effects.glassBorder,
            effects.glassBorder.withValues(alpha: effects.glassBorder.a * 0.25),
          ],
        );
        shadows = palette.shadowLow;
      case AppCardVariant.gradient:
        fillGradient = gradient ?? effects.heroGradient;
        shadows = effects.glowShadows(palette.primary);
        hoverShadows = effects.glowShadows(palette.primary, intensity: 1.5);
        edge = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            Colors.white.withValues(alpha: 0.40),
            Colors.white.withValues(alpha: 0.02),
          ],
        );
        overlay = palette.onPrimary;
        lift = interactive ? 2 : 0;
    }
    var content = padding == EdgeInsets.zero
        ? child
        : Padding(padding: padding, child: child);
    if (variant == AppCardVariant.gradient) {
      content = DefaultTextStyle.merge(
        style: TextStyle(color: palette.onPrimary),
        child: IconTheme.merge(
          data: IconThemeData(color: palette.onPrimary),
          child: content,
        ),
      );
    }
    Widget result = AppSurface(
      onTap: onTap,
      onLongPress: onLongPress,
      semanticLabel: semanticLabel,
      selected: selected,
      borderRadius: borderRadius,
      color: fill,
      gradient: fillGradient,
      borderColor: selected == true ? palette.accent : outline,
      hoverBorderColor: hoverOutline,
      borderWidth: selected == true ? 1.5 : 1,
      borderGradient: selected == true ? null : edge,
      shadows: shadows,
      hoverShadows: hoverShadows,
      overlayColor: overlay,
      hoverOpacity: variant == AppCardVariant.gradient ? 0.06 : 0.03,
      pressOpacity: variant == AppCardVariant.gradient ? 0.12 : 0.06,
      pressedScale: 0.985,
      lift: lift,
      sheen: interactive && variant == AppCardVariant.gradient,
      child: content,
    );
    if (variant == AppCardVariant.glass) {
      result = ClipRRect(
        borderRadius: borderRadius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
          child: result,
        ),
      );
    }
    if (margin != null) {
      result = Padding(padding: margin!, child: result);
    }
    return result;
  }
}
