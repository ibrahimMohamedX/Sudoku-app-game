import 'package:flutter/material.dart';

import '../../localization/app_localizations.dart';
import '../../responsive/responsive.dart';
import '../../theme/theme.dart';
import '../animations/app_progress.dart';
import 'app_surface.dart';

class MainButton extends StatelessWidget {
  const MainButton({
    super.key,
    required this.text,
    this.onTap,
    this.bgColor,
    this.textColor,
    this.widthFactor,
    this.child,
    this.height,
    this.gradient,
    this.isLoading = false,
    this.textStyle,
    this.border,
    this.radius,
    this.isMobile = false,
    this.fill = false,
  });

  final String text;
  final VoidCallback? onTap;
  final Color? bgColor;
  final Color? textColor;
  final double? widthFactor;
  final Widget? child;
  final double? height;
  final Gradient? gradient;
  final bool isLoading;
  final bool isMobile;
  final TextStyle? textStyle;
  final BoxBorder? border;
  final BorderRadiusGeometry? radius;
  final bool fill;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final interactive = onTap != null && !isLoading;
    final disabled = onTap == null && !isLoading;
    final background = disabled
        ? palette.surfaceSunken
        : (bgColor ?? palette.primary);
    final foreground = disabled
        ? palette.textTertiary
        : (textColor ?? _foregroundFor(palette, bgColor));
    final resolved = (radius ?? context.shape.buttonRadius).resolve(
      Directionality.of(context),
    );
    final boxBorder = border;
    final Color? outline = boxBorder is Border ? boxBorder.top.color : null;
    final glow = !disabled && gradient == null && bgColor == null;

    return AppSurface(
      onTap: interactive ? onTap : null,
      enabled: interactive,
      semanticLabel: text,
      semanticValue: isLoading
          ? AppLocalizations.of(context).text('app.loading')
          : null,
      asControl: true,
      excludeChildSemantics: child == null,
      borderRadius: resolved,
      color: background,
      gradient: disabled ? null : gradient,
      borderColor: outline,
      shadows: glow
          ? <BoxShadow>[
              BoxShadow(
                color: palette.primary.withValues(
                  alpha: palette.isDark ? 0.30 : 0.24,
                ),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ]
          : null,
      overlayColor: foreground,
      hoverOpacity: 0.10,
      pressOpacity: 0.18,
      width: fill
          ? double.infinity
          : Responsive.width(context, widthFactor ?? 1),
      height: height ?? AppSizes.controlLg,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          AnimatedOpacity(
            opacity: isLoading ? 0 : 1,
            duration: AppMotion.scaled(context, AppDurations.fast),
            child: Center(child: child ?? _label(context, foreground)),
          ),
          if (isLoading) AppSpinner(color: foreground),
        ],
      ),
    );
  }

  Widget _label(BuildContext context, Color foreground) {
    final base =
        textStyle ??
        context.textStyles.button.copyWith(fontSize: isMobile ? 13 : 15);
    return Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      textAlign: TextAlign.center,
      style: base.color == null ? base.copyWith(color: foreground) : base,
    );
  }
}

Color _foregroundFor(AppPalette palette, Color? background) {
  if (background == null) {
    return palette.onPrimary;
  }
  const dark = Color(0xFF0B1220);
  return AppPalette.contrastRatio(Colors.white, background) >=
          AppPalette.contrastRatio(dark, background)
      ? Colors.white
      : dark;
}
