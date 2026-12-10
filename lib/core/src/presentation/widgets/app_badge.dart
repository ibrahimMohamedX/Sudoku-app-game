import 'package:flutter/material.dart';

import '../../theme/theme.dart';

class AppBadge extends StatelessWidget {
  const AppBadge({
    super.key,
    required this.label,
    this.status,
    this.icon,
    this.compact = false,
  });

  final String label;
  final AppStatus? status;
  final IconData? icon;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final background = status == null
        ? palette.surfaceSunken
        : palette.status(status!).container;
    final foreground = status == null
        ? palette.textSecondary
        : palette.status(status!).onContainer;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        borderRadius: context.shape.pillRadius,
        border: Border.all(color: foreground.withValues(alpha: 0.16)),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? AppSpacing.sm : AppSpacing.md,
          vertical: compact ? 2 : AppSpacing.xs,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (icon != null) ...<Widget>[
              Icon(icon, size: 14, color: foreground),
              const SizedBox(width: AppSpacing.xs),
            ],
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.textStyles.labelSmall.copyWith(
                  color: foreground,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AppCountBadge extends StatelessWidget {
  const AppCountBadge({
    super.key,
    required this.child,
    required this.count,
    this.max = 99,
  });

  final Widget child;
  final int count;
  final int max;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        child,
        PositionedDirectional(
          top: -6,
          end: -6,
          child: AnimatedScale(
            scale: count > 0 ? 1 : 0,
            duration: AppMotion.scaled(context, AppDurations.fast),
            curve: AppCurves.spring,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: palette.danger.main,
                borderRadius: context.shape.pillRadius,
                border: Border.all(color: palette.surface, width: 2),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                child: Text(
                  count > max ? '$max+' : '$count',
                  style: AppTextStyles.tabular(
                    context.textStyles.labelSmall.copyWith(
                      color: palette.danger.onMain,
                      fontSize: 10,
                      height: 1.2,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class AppDotBadge extends StatelessWidget {
  const AppDotBadge({
    super.key,
    required this.child,
    this.show = true,
    this.status = AppStatus.danger,
  });

  final Widget child;
  final bool show;
  final AppStatus status;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        child,
        PositionedDirectional(
          top: -2,
          end: -2,
          child: AnimatedScale(
            scale: show ? 1 : 0,
            duration: AppMotion.scaled(context, AppDurations.fast),
            curve: AppCurves.spring,
            child: Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: palette.status(status).main,
                shape: BoxShape.circle,
                border: Border.all(color: palette.surface, width: 2),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
