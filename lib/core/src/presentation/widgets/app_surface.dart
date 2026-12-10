import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/theme.dart';
import '../animations/app_interactive.dart';

enum _Pulse { none, ripple, sheen }

class AppSurface extends StatelessWidget {
  const AppSurface({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.enabled = true,
    this.borderRadius,
    this.color,
    this.gradient,
    this.borderColor,
    this.hoverBorderColor,
    this.borderWidth = 1,
    this.borderGradient,
    this.shadows,
    this.hoverShadows,
    this.overlayColor,
    this.hoverOpacity = 0.06,
    this.pressOpacity = 0.12,
    this.padding,
    this.width,
    this.height,
    this.alignment,
    this.semanticLabel,
    this.semanticValue,
    this.selected,
    this.expanded,
    this.asControl = false,
    this.excludeChildSemantics = false,
    this.pressedScale = AppMotion.pressedScale,
    this.lift = 0,
    this.sheen = false,
    this.minTapSize,
    this.haptic = AppHaptic.none,
    this.focusNode,
    this.autofocus = false,
    this.clip = true,
    this.duration,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final bool enabled;
  final BorderRadius? borderRadius;
  final Color? color;
  final Gradient? gradient;
  final Color? borderColor;
  final Color? hoverBorderColor;
  final double borderWidth;
  final Gradient? borderGradient;
  final List<BoxShadow>? shadows;
  final List<BoxShadow>? hoverShadows;
  final Color? overlayColor;
  final double hoverOpacity;
  final double pressOpacity;
  final EdgeInsetsGeometry? padding;
  final double? width;
  final double? height;
  final AlignmentGeometry? alignment;
  final String? semanticLabel;
  final String? semanticValue;
  final bool? selected;
  final bool? expanded;
  final bool asControl;
  final bool excludeChildSemantics;
  final double pressedScale;
  final double lift;
  final bool sheen;
  final Size? minTapSize;
  final AppHaptic haptic;
  final FocusNode? focusNode;
  final bool autofocus;
  final bool clip;
  final Duration? duration;

  Widget _surface(BuildContext context, AppInteraction state) {
    final palette = context.palette;
    final radius = borderRadius ?? context.shape.cardRadius;
    final spec = state.spec;
    final tint = overlayColor ?? palette.textPrimary;
    final overlayAlpha = state.pressed && spec.press
        ? pressOpacity
        : (state.hovered && spec.hover ? hoverOpacity : 0.0);
    final outline = state.hovered && hoverBorderColor != null
        ? hoverBorderColor
        : borderColor;
    final base = state.hovered && hoverShadows != null ? hoverShadows : shadows;
    final shadow = state.focused && state.showFocusRing
        ? <BoxShadow>[...?base, ...context.effects.focusRing]
        : base;
    final animation = state.ripple;
    final pulse = animation == null
        ? _Pulse.none
        : (spec.ripple ? _Pulse.ripple : (sheen ? _Pulse.sheen : _Pulse.none));
    Widget result = AnimatedContainer(
      duration: AppMotion.scaled(context, duration ?? AppDurations.fast),
      curve: AppCurves.standard,
      width: width,
      height: height,
      alignment: alignment,
      padding: padding,
      clipBehavior: clip ? Clip.antiAlias : Clip.none,
      transform: lift > 0
          ? Matrix4.translationValues(
              0,
              state.hovered && spec.hover ? -lift : 0,
              0,
            )
          : null,
      decoration: BoxDecoration(
        color: gradient == null ? color : null,
        gradient: gradient,
        borderRadius: radius,
        border: outline == null || borderGradient != null
            ? null
            : Border.all(color: outline, width: borderWidth),
        boxShadow: shadow,
      ),
      foregroundDecoration: overlayAlpha == 0
          ? null
          : BoxDecoration(
              color: tint.withValues(alpha: overlayAlpha),
              borderRadius: radius,
            ),
      child: child,
    );
    if (pulse != _Pulse.none || borderGradient != null) {
      result = CustomPaint(
        foregroundPainter: _SurfacePainter(
          animation: pulse == _Pulse.none ? null : animation,
          pulse: pulse,
          origin: state.rippleOrigin,
          tint: pulse == _Pulse.sheen
              ? context.effects.sheen
              : tint.withValues(alpha: math.max(pressOpacity, 0.12)),
          radius: radius,
          borderGradient: borderGradient,
          borderWidth: borderWidth,
        ),
        child: result,
      );
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    if (!asControl && onTap == null && onLongPress == null) {
      return _surface(context, AppInteraction.idle);
    }
    return AppInteractive(
      enabled: enabled,
      onTap: onTap,
      onLongPress: onLongPress,
      pressedScale: pressedScale,
      focusNode: focusNode,
      autofocus: autofocus,
      semanticLabel: semanticLabel,
      semanticValue: semanticValue,
      selected: selected,
      expanded: expanded,
      isControl: asControl,
      excludeChildSemantics: excludeChildSemantics,
      pulse: sheen,
      minTapSize: minTapSize,
      haptic: haptic,
      builder: _surface,
    );
  }
}

class _SurfacePainter extends CustomPainter {
  _SurfacePainter({
    required this.animation,
    required this.pulse,
    required this.origin,
    required this.tint,
    required this.radius,
    required this.borderGradient,
    required this.borderWidth,
  }) : super(repaint: animation);

  final Animation<double>? animation;
  final _Pulse pulse;
  final Offset? origin;
  final Color tint;
  final BorderRadius radius;
  final Gradient? borderGradient;
  final double borderWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = radius.toRRect(rect);
    final t = animation?.value ?? 0;
    if (pulse != _Pulse.none && t > 0 && t < 1) {
      canvas.save();
      canvas.clipRRect(rrect);
      if (pulse == _Pulse.ripple) {
        _ripple(canvas, size, t);
      } else {
        _sheen(canvas, size, t);
      }
      canvas.restore();
    }
    final gradient = borderGradient;
    if (gradient != null) {
      canvas.drawRRect(
        rrect.deflate(borderWidth / 2),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = borderWidth
          ..shader = gradient.createShader(rect),
      );
    }
  }

  void _ripple(Canvas canvas, Size size, double t) {
    final expand = Curves.easeOutCubic.transform(
      (t / 0.7).clamp(0.0, 1.0).toDouble(),
    );
    final fade = Curves.easeIn.transform(
      ((t - 0.4) / 0.6).clamp(0.0, 1.0).toDouble(),
    );
    final center = origin ?? size.center(Offset.zero);
    final reach = <Offset>[
      Offset.zero,
      Offset(size.width, 0),
      Offset(0, size.height),
      Offset(size.width, size.height),
    ].map((corner) => (corner - center).distance).reduce(math.max);
    canvas.drawCircle(
      center,
      reach * expand,
      Paint()..color = tint.withValues(alpha: tint.a * (1 - fade)),
    );
  }

  void _sheen(Canvas canvas, Size size, double t) {
    final progress = Curves.easeInOutCubic.transform(t);
    final band = size.width * 0.55;
    final left = -band + (size.width + band * 2) * progress;
    final fade =
        1 -
        Curves.easeIn.transform(((t - 0.65) / 0.35).clamp(0.0, 1.0).toDouble());
    final rect = Rect.fromLTWH(
      left,
      -size.height * 0.2,
      band,
      size.height * 1.4,
    );
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          colors: <Color>[
            tint.withValues(alpha: 0),
            tint.withValues(alpha: tint.a * fade),
            tint.withValues(alpha: 0),
          ],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(covariant _SurfacePainter oldDelegate) {
    return oldDelegate.animation != animation ||
        oldDelegate.pulse != pulse ||
        oldDelegate.origin != origin ||
        oldDelegate.tint != tint ||
        oldDelegate.radius != radius ||
        oldDelegate.borderGradient != borderGradient ||
        oldDelegate.borderWidth != borderWidth;
  }
}
