import 'package:flutter/material.dart';

import '../../theme/theme.dart';
import '../animations/app_interactive.dart';
import 'app_surface.dart';
import 'app_toggle.dart';

class AppSelectableTile extends StatelessWidget {
  const AppSelectableTile({
    super.key,
    required this.title,
    required this.selected,
    required this.onTap,
    this.subtitle,
    this.leading,
    this.trailing,
  });

  final String title;
  final String? subtitle;
  final bool selected;
  final VoidCallback? onTap;
  final Widget? leading;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final sub = subtitle;
    return AppSurface(
      onTap: onTap,
      semanticLabel: sub == null ? title : '$title. $sub',
      selected: selected,
      asControl: true,
      excludeChildSemantics: true,
      haptic: AppHaptic.selection,
      borderRadius: context.shape.cardRadius,
      color: selected ? palette.primaryContainer : palette.surface,
      gradient: selected
          ? AppColorMath.linear(
              <Color>[
                palette.primaryContainer,
                Color.alphaBlend(
                  palette.accent.withValues(alpha: 0.10),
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
                color: palette.accent.withValues(alpha: 0.16),
                blurRadius: 14,
                offset: const Offset(0, 4),
              ),
            ]
          : null,
      borderColor: selected ? palette.accent : palette.border,
      hoverBorderColor: selected ? palette.accent : palette.borderStrong,
      borderWidth: selected ? 1.5 : 1,
      pressedScale: 0.99,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      child: Row(
        children: <Widget>[
          if (leading != null) ...<Widget>[
            leading!,
            const SizedBox(width: AppSpacing.md),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  style: context.textStyles.titleMedium.copyWith(
                    color: selected
                        ? palette.onPrimaryContainer
                        : palette.textPrimary,
                  ),
                ),
                if (sub != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      sub,
                      style: context.textStyles.bodySmall.copyWith(
                        color: selected
                            ? palette.onPrimaryContainer
                            : palette.textSecondary,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          trailing ?? _RadioMark(selected: selected),
        ],
      ),
    );
  }
}

class _RadioMark extends StatelessWidget {
  const _RadioMark({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final duration = AppMotion.scaled(context, AppDurations.normal);
    return AnimatedContainer(
      duration: duration,
      curve: AppCurves.standard,
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: selected ? palette.accent : palette.inputBorder,
          width: 2,
        ),
      ),
      alignment: Alignment.center,
      child: AnimatedContainer(
        duration: duration,
        curve: AppCurves.springSnappy,
        width: selected ? 10 : 0,
        height: selected ? 10 : 0,
        decoration: BoxDecoration(
          color: palette.accent,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}

class AppRadioGroup<T> extends StatelessWidget {
  const AppRadioGroup({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
    this.gap = AppSpacing.sm,
  });

  final Map<T, String> options;
  final T? value;
  final ValueChanged<T> onChanged;
  final double gap;

  @override
  Widget build(BuildContext context) {
    final entries = options.entries.toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        for (var index = 0; index < entries.length; index++) ...<Widget>[
          if (index > 0) SizedBox(height: gap),
          AppSelectableTile(
            title: entries[index].value,
            selected: entries[index].key == value,
            onTap: () => onChanged(entries[index].key),
          ),
        ],
      ],
    );
  }
}

class AppSwitchTile extends StatelessWidget {
  const AppSwitchTile({
    super.key,
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
    this.icon,
  });

  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool>? onChanged;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final sub = subtitle;
    final enabled = onChanged != null;
    return Semantics(
      toggled: value,
      enabled: enabled,
      label: sub == null ? title : '$title. $sub',
      excludeSemantics: true,
      onTap: enabled ? () => onChanged!(!value) : null,
      child: AppSurface(
        onTap: enabled ? () => onChanged!(!value) : null,
        enabled: enabled,
        haptic: AppHaptic.selection,
        borderRadius: context.shape.cardRadius,
        color: palette.surface,
        borderColor: value
            ? palette.accent.withValues(alpha: 0.55)
            : palette.border,
        hoverBorderColor: palette.borderStrong,
        pressedScale: 0.99,
        padding: const EdgeInsetsDirectional.only(
          start: AppSpacing.lg,
          end: AppSpacing.lg,
          top: AppSpacing.md,
          bottom: AppSpacing.md,
        ),
        child: Row(
          children: <Widget>[
            if (icon != null) ...<Widget>[
              Icon(icon, color: value ? palette.accent : palette.textSecondary),
              const SizedBox(width: AppSpacing.md),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    title,
                    style: context.textStyles.titleMedium.copyWith(
                      color: enabled
                          ? palette.textPrimary
                          : palette.textTertiary,
                    ),
                  ),
                  if (sub != null)
                    Text(
                      sub,
                      style: context.textStyles.bodySmall.copyWith(
                        color: palette.textSecondary,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            AppSwitch(value: value, onChanged: onChanged, tapTarget: false),
          ],
        ),
      ),
    );
  }
}

class AppCheckboxTile extends StatelessWidget {
  const AppCheckboxTile({
    super.key,
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final sub = subtitle;
    final enabled = onChanged != null;
    return Semantics(
      checked: value,
      enabled: enabled,
      label: sub == null ? title : '$title. $sub',
      excludeSemantics: true,
      onTap: enabled ? () => onChanged!(!value) : null,
      child: AppSurface(
        onTap: enabled ? () => onChanged!(!value) : null,
        enabled: enabled,
        haptic: AppHaptic.selection,
        borderRadius: context.shape.cardRadius,
        color: value ? palette.primaryContainer : palette.surface,
        borderColor: value ? palette.accent : palette.border,
        hoverBorderColor: value ? palette.accent : palette.borderStrong,
        pressedScale: 0.99,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        child: Row(
          children: <Widget>[
            AppCheckbox(value: value, onChanged: onChanged, tapTarget: false),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    title,
                    style: context.textStyles.bodyLarge.copyWith(
                      color: enabled
                          ? (value
                                ? palette.onPrimaryContainer
                                : palette.textPrimary)
                          : palette.textTertiary,
                    ),
                  ),
                  if (sub != null)
                    Text(
                      sub,
                      style: context.textStyles.bodySmall.copyWith(
                        color: value
                            ? palette.onPrimaryContainer
                            : palette.textSecondary,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AppSegment<T> {
  const AppSegment({required this.value, required this.label, this.icon});

  final T value;
  final String label;
  final IconData? icon;
}

class AppSegmentedControl<T> extends StatelessWidget {
  const AppSegmentedControl({
    super.key,
    required this.segments,
    required this.selected,
    required this.onChanged,
    this.height = 48,
  });

  final List<AppSegment<T>> segments;
  final T selected;
  final ValueChanged<T> onChanged;
  final double height;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final shape = context.shape;
    final count = segments.length;
    final index = segments.indexWhere((segment) => segment.value == selected);
    final duration = AppMotion.scaled(context, AppDurations.slow);
    final innerRadius = BorderRadius.circular(
      (shape.button - 4).clamp(2.0, double.infinity).toDouble(),
    );
    return Container(
      height: height,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: palette.surfaceSunken,
        borderRadius: shape.buttonRadius,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final segmentWidth = constraints.maxWidth / count;
          return Stack(
            children: <Widget>[
              if (index >= 0)
                AnimatedPositionedDirectional(
                  duration: duration,
                  curve: AppCurves.springSnappy,
                  start: segmentWidth * index,
                  top: 0,
                  bottom: 0,
                  width: segmentWidth,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: palette.surfaceRaised,
                      borderRadius: innerRadius,
                      border: palette.isDark
                          ? Border.all(color: palette.border)
                          : null,
                      boxShadow: palette.shadowLow,
                    ),
                  ),
                ),
              Row(
                children: <Widget>[
                  for (final segment in segments)
                    Expanded(
                      child: AppSurface(
                        onTap: () => onChanged(segment.value),
                        semanticLabel: segment.label,
                        selected: segment.value == selected,
                        asControl: true,
                        excludeChildSemantics: true,
                        haptic: AppHaptic.selection,
                        borderRadius: innerRadius,
                        pressedScale: 0.97,
                        hoverOpacity: segment.value == selected ? 0 : 0.05,
                        pressOpacity: 0.08,
                        alignment: Alignment.center,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            if (segment.icon != null) ...<Widget>[
                              Icon(
                                segment.icon,
                                size: 18,
                                color: segment.value == selected
                                    ? palette.accent
                                    : palette.textSecondary,
                              ),
                              const SizedBox(width: 6),
                            ],
                            Flexible(
                              child: AnimatedDefaultTextStyle(
                                duration: AppMotion.scaled(
                                  context,
                                  AppDurations.normal,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: context.textStyles.labelLarge.copyWith(
                                  color: segment.value == selected
                                      ? palette.textPrimary
                                      : palette.textSecondary,
                                ),
                                child: Text(segment.label),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
