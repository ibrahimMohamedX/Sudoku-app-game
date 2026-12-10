import 'package:flutter/material.dart';

import '../../theme/theme.dart';
import '../animations/app_interactive.dart';
import 'app_surface.dart';

class AppChip extends StatelessWidget {
  const AppChip({
    super.key,
    required this.label,
    this.selected = false,
    this.onTap,
    this.icon,
    this.onDeleted,
    this.deleteTooltip,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final IconData? icon;
  final VoidCallback? onDeleted;
  final String? deleteTooltip;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final foreground = selected
        ? palette.onPrimaryContainer
        : palette.textSecondary;
    final leading = icon ?? (selected ? Icons.check_rounded : null);
    return AppSurface(
      onTap: onTap,
      semanticLabel: label,
      selected: selected,
      asControl: onTap != null,
      excludeChildSemantics: true,
      minTapSize: const Size(0, AppSizes.minTapTarget),
      haptic: AppHaptic.selection,
      borderRadius: context.shape.pillRadius,
      color: selected ? palette.primaryContainer : palette.surface,
      gradient: selected
          ? AppColorMath.linear(
              <Color>[
                palette.primaryContainer,
                Color.alphaBlend(
                  palette.accent.withValues(alpha: 0.16),
                  palette.primaryContainer,
                ),
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              steps: 3,
            )
          : null,
      shadows: selected
          ? <BoxShadow>[
              BoxShadow(
                color: palette.accent.withValues(alpha: 0.20),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ]
          : null,
      borderColor: selected ? palette.accent : palette.border,
      hoverBorderColor: selected ? palette.accent : palette.borderStrong,
      pressedScale: 0.95,
      padding: const EdgeInsetsDirectional.only(
        start: AppSpacing.md,
        end: AppSpacing.md,
        top: AppSpacing.sm,
        bottom: AppSpacing.sm,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (leading != null) ...<Widget>[
            AnimatedSwitcher(
              duration: AppMotion.scaled(context, AppDurations.fast),
              switchInCurve: AppCurves.spring,
              transitionBuilder: (child, animation) {
                return ScaleTransition(scale: animation, child: child);
              },
              child: Icon(
                leading,
                key: ValueKey<IconData>(leading),
                size: 16,
                color: foreground,
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
          ],
          Text(
            label,
            style: context.textStyles.labelMedium.copyWith(color: foreground),
          ),
          if (onDeleted != null) ...<Widget>[
            const SizedBox(width: AppSpacing.xs),
            Semantics(
              button: true,
              label: deleteTooltip,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onDeleted,
                child: Icon(Icons.close_rounded, size: 16, color: foreground),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class AppChoiceChips<T> extends StatelessWidget {
  const AppChoiceChips({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
    this.spacing = AppSpacing.sm,
  });

  final Map<T, String> options;
  final T? selected;
  final ValueChanged<T> onSelected;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: spacing,
      runSpacing: spacing,
      children: <Widget>[
        for (final entry in options.entries)
          AppChip(
            label: entry.value,
            selected: entry.key == selected,
            onTap: () => onSelected(entry.key),
          ),
      ],
    );
  }
}
