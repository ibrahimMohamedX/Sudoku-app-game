import 'package:flutter/material.dart';

import '../../theme/theme.dart';

class AnimatedStatusIcon extends StatelessWidget {
  const AnimatedStatusIcon({
    super.key,
    required this.status,
    this.size = AppSizes.statusBadge,
    this.icon,
    this.halo = true,
  });

  final AppStatus status;
  final double size;
  final IconData? icon;
  final bool halo;

  static IconData defaultIcon(AppStatus status) {
    return switch (status) {
      AppStatus.success => Icons.check_rounded,
      AppStatus.warning => Icons.priority_high_rounded,
      AppStatus.danger => Icons.close_rounded,
      AppStatus.info => Icons.info_outline_rounded,
    };
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final effects = context.effects;
    final colors = palette.status(status);
    final gradient = switch (status) {
      AppStatus.success => effects.successGradient,
      AppStatus.warning => effects.warningGradient,
      AppStatus.danger => effects.dangerGradient,
      AppStatus.info => effects.infoGradient,
    };
    final disc = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: gradient,
        shape: BoxShape.circle,
        boxShadow: effects.glowShadows(colors.main, intensity: 0.8),
      ),
      alignment: Alignment.center,
      child: Icon(
        icon ?? defaultIcon(status),
        size: size * 0.5,
        color: colors.onMain,
      ),
    );
    final badge = halo
        ? SizedBox(
            width: size * 1.55,
            height: size * 1.55,
            child: Stack(
              alignment: Alignment.center,
              children: <Widget>[
                Container(
                  width: size * 1.55,
                  height: size * 1.55,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: colors.main.withValues(alpha: 0.07),
                  ),
                ),
                Container(
                  width: size * 1.25,
                  height: size * 1.25,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: colors.main.withValues(alpha: 0.13),
                  ),
                ),
                disc,
              ],
            ),
          )
        : disc;
    if (AppMotion.reduced(context)) {
      return badge;
    }
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.6, end: 1),
      duration: AppMotion.scaled(context, AppDurations.slow),
      curve: AppCurves.spring,
      child: badge,
      builder: (context, value, child) {
        return Opacity(
          opacity: value.clamp(0.0, 1.0).toDouble(),
          child: Transform.scale(scale: value, child: child),
        );
      },
    );
  }
}
