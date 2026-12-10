import 'package:flutter/material.dart';

import '../../localization/app_localizations.dart';
import '../../theme/theme.dart';
import '../animations/app_animated_number.dart';
import '../animations/app_expandable.dart';
import 'app_surface.dart';
import 'app_card.dart';

class AppListTile extends StatelessWidget {
  const AppListTile({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.selected = false,
    this.expanded,
    this.showChevron = false,
    this.padding = const EdgeInsets.symmetric(
      horizontal: AppSpacing.lg,
      vertical: AppSpacing.md,
    ),
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool selected;
  final bool? expanded;
  final bool showChevron;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final sub = subtitle;
    final row = Padding(
      padding: padding,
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
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.textStyles.titleMedium.copyWith(
                    color: selected ? palette.accent : palette.textPrimary,
                  ),
                ),
                if (sub != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      sub,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: context.textStyles.bodySmall.copyWith(
                        color: palette.textSecondary,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (trailing != null) ...<Widget>[
            const SizedBox(width: AppSpacing.md),
            trailing!,
          ],
          if (showChevron) ...<Widget>[
            const SizedBox(width: AppSpacing.sm),
            Icon(
              Directionality.of(context) == TextDirection.rtl
                  ? Icons.chevron_left_rounded
                  : Icons.chevron_right_rounded,
              color: palette.textTertiary,
            ),
          ],
        ],
      ),
    );
    return AppSurface(
      onTap: onTap,
      semanticLabel: sub == null ? title : '$title. $sub',
      selected: onTap == null || expanded != null ? null : selected,
      expanded: expanded,
      excludeChildSemantics: true,
      borderRadius: BorderRadius.zero,
      color: selected ? palette.primaryContainer : Colors.transparent,
      gradient: selected
          ? LinearGradient(
              begin: AlignmentDirectional.centerStart,
              end: AlignmentDirectional.centerEnd,
              colors: <Color>[
                palette.primaryContainer,
                palette.primaryContainer.withValues(alpha: 0.0),
              ],
            )
          : null,
      pressedScale: 1,
      clip: false,
      child: row,
    );
  }
}

class AppSectionHeader extends StatelessWidget {
  const AppSectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.onAction,
    this.padding = EdgeInsets.zero,
  });

  final String title;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final sub = subtitle;
    return Padding(
      padding: padding,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Semantics(
                  header: true,
                  child: Text(
                    title,
                    style: context.textStyles.titleLarge.copyWith(
                      color: palette.textPrimary,
                    ),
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
          if (actionLabel != null && onAction != null)
            TextButton(onPressed: onAction, child: Text(actionLabel!)),
        ],
      ),
    );
  }
}

class AppDivider extends StatelessWidget {
  const AppDivider({super.key, this.label, this.indent = 0});

  final String? label;
  final double indent;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final line = Expanded(child: Divider(height: 1, color: palette.border));
    final text = label;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: indent),
      child: text == null
          ? Divider(height: 1, color: palette.border)
          : Row(
              children: <Widget>[
                line,
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                  ),
                  child: Text(
                    text,
                    style: context.textStyles.labelMedium.copyWith(
                      color: palette.textTertiary,
                    ),
                  ),
                ),
                line,
              ],
            ),
    );
  }
}

class AppBanner extends StatelessWidget {
  const AppBanner({
    super.key,
    required this.message,
    this.status = AppStatus.info,
    this.title,
    this.icon,
    this.actionLabel,
    this.onAction,
    this.onDismiss,
  });

  final String message;
  final AppStatus status;
  final String? title;
  final IconData? icon;
  final String? actionLabel;
  final VoidCallback? onAction;
  final VoidCallback? onDismiss;

  static IconData _iconFor(AppStatus status) {
    return switch (status) {
      AppStatus.success => Icons.check_circle_outline_rounded,
      AppStatus.warning => Icons.warning_amber_rounded,
      AppStatus.danger => Icons.error_outline_rounded,
      AppStatus.info => Icons.info_outline_rounded,
    };
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final colors = palette.status(status);
    final heading = title;
    return Semantics(
      liveRegion: true,
      container: true,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: colors.container,
          borderRadius: context.shape.cardRadius,
        ),
        child: Material(
          type: MaterialType.transparency,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Icon(icon ?? _iconFor(status), color: colors.main),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    if (heading != null)
                      Text(
                        heading,
                        style: context.textStyles.titleMedium.copyWith(
                          color: colors.onContainer,
                        ),
                      ),
                    Text(
                      message,
                      style: context.textStyles.bodyMedium.copyWith(
                        color: colors.onContainer,
                      ),
                    ),
                    if (actionLabel != null && onAction != null)
                      Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.sm),
                        child: InkWell(
                          onTap: onAction,
                          child: Text(
                            actionLabel!,
                            style: context.textStyles.labelLarge.copyWith(
                              color: colors.onContainer,
                              decoration: TextDecoration.underline,
                              decorationColor: colors.onContainer,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              if (onDismiss != null)
                InkResponse(
                  onTap: onDismiss,
                  radius: 18,
                  child: Semantics(
                    button: true,
                    label: AppLocalizations.of(context).text('app.dismiss'),
                    child: Icon(
                      Icons.close_rounded,
                      size: AppSizes.iconSm,
                      color: colors.onContainer,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class AppAccordion extends StatefulWidget {
  const AppAccordion({
    super.key,
    required this.title,
    required this.child,
    this.subtitle,
    this.leading,
    this.initiallyExpanded = false,
    this.onChanged,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget child;
  final bool initiallyExpanded;
  final ValueChanged<bool>? onChanged;

  @override
  State<AppAccordion> createState() => _AppAccordionState();
}

class _AppAccordionState extends State<AppAccordion> {
  late bool _expanded = widget.initiallyExpanded;

  void _toggle() {
    setState(() => _expanded = !_expanded);
    widget.onChanged?.call(_expanded);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          AppListTile(
            title: widget.title,
            subtitle: widget.subtitle,
            leading: widget.leading,
            expanded: _expanded,
            onTap: _toggle,
            trailing: AnimatedRotation(
              turns: _expanded ? 0.5 : 0,
              duration: AppMotion.scaled(context, AppDurations.normal),
              curve: AppCurves.standard,
              child: Icon(
                Icons.keyboard_arrow_down_rounded,
                color: palette.textSecondary,
              ),
            ),
          ),
          AppExpandable(
            expanded: _expanded,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                0,
                AppSpacing.lg,
                AppSpacing.lg,
              ),
              child: widget.child,
            ),
          ),
        ],
      ),
    );
  }
}

class AppStatCard extends StatelessWidget {
  const AppStatCard({
    super.key,
    required this.label,
    required this.value,
    this.icon,
    this.delta,
    this.deltaStatus,
    this.formatter,
    this.onTap,
    this.accent,
  });

  final String label;
  final double value;
  final IconData? icon;
  final String? delta;
  final AppStatus? deltaStatus;
  final String Function(double value)? formatter;
  final VoidCallback? onTap;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final change = delta;
    final hue = accent ?? palette.accent;
    final tileTop = Color.alphaBlend(
      hue.withValues(alpha: palette.isDark ? 0.34 : 0.22),
      palette.surface,
    );
    final tileBottom = Color.alphaBlend(
      hue.withValues(alpha: palette.isDark ? 0.16 : 0.08),
      palette.surface,
    );
    final iconColor = AppColorMath.ensureLightness(
      hue,
      <Color>[tileTop],
      3,
      darken: !palette.isDark,
    );
    final tone = deltaStatus == null ? null : palette.status(deltaStatus!);
    return AppCard(
      onTap: onTap,
      semanticLabel: label,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            children: <Widget>[
              if (icon != null) ...<Widget>[
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: <Color>[tileTop, tileBottom],
                    ),
                    border: Border.all(color: hue.withValues(alpha: 0.20)),
                    borderRadius: context.shape.inputRadius,
                  ),
                  child: Icon(icon, size: 20, color: iconColor),
                ),
                const SizedBox(width: AppSpacing.md),
              ],
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textStyles.labelLarge.copyWith(
                    color: palette.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          AppAnimatedNumber(
            value: value,
            formatter: formatter,
            style: context.textStyles.displayMedium.copyWith(
              color: palette.textPrimary,
            ),
          ),
          if (change != null) ...<Widget>[
            const SizedBox(height: AppSpacing.sm),
            DecoratedBox(
              decoration: BoxDecoration(
                color: tone?.container ?? palette.surfaceSunken,
                borderRadius: context.shape.pillRadius,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: 2,
                ),
                child: Text(
                  change,
                  style: AppTextStyles.tabular(
                    context.textStyles.labelSmall.copyWith(
                      color: tone?.onContainer ?? palette.textSecondary,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
