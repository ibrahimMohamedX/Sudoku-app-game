import 'package:flutter/material.dart';

import '../../localization/app_localizations.dart';
import '../../theme/theme.dart';
import '../animations/app_interactive.dart';
import '../animations/app_progress.dart';
import 'app_surface.dart';

enum AppButtonVariant { filled, tonal, outlined, text, danger }

enum AppButtonSize { small, medium, large }

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.onLongPress,
    this.variant = AppButtonVariant.filled,
    this.size = AppButtonSize.medium,
    this.icon,
    this.trailingIcon,
    this.isLoading = false,
    this.result,
    this.expand = false,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final VoidCallback? onLongPress;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final IconData? icon;
  final IconData? trailingIcon;
  final bool isLoading;
  final AppStatus? result;
  final bool expand;
  final String? semanticLabel;
  final FocusNode? focusNode;
  final bool autofocus;

  double get _height => switch (size) {
    AppButtonSize.small => AppSizes.controlSm,
    AppButtonSize.medium => AppSizes.controlMd,
    AppButtonSize.large => AppSizes.controlLg,
  };

  double get _fontSize => switch (size) {
    AppButtonSize.small => 13,
    AppButtonSize.medium => 15,
    AppButtonSize.large => 16,
  };

  double get _horizontal => switch (size) {
    AppButtonSize.small => AppSpacing.lg,
    AppButtonSize.medium => AppSpacing.xl,
    AppButtonSize.large => AppSpacing.xl + AppSpacing.xs,
  };

  static IconData _resultIcon(AppStatus status) {
    return switch (status) {
      AppStatus.success => Icons.check_rounded,
      AppStatus.danger => Icons.error_outline_rounded,
      AppStatus.warning => Icons.priority_high_rounded,
      AppStatus.info => Icons.info_outline_rounded,
    };
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final effects = context.effects;
    final interactive = onPressed != null && !isLoading;
    final disabled = onPressed == null && !isLoading;
    final status = result;
    final tone = status == null ? null : palette.status(status);
    final isSolid =
        status != null ||
        variant == AppButtonVariant.filled ||
        variant == AppButtonVariant.danger;

    final Color background;
    final Color foreground;
    Gradient? fill;
    Color? outline;
    Color? hoverOutline;
    Color? glow;
    switch (variant) {
      case AppButtonVariant.filled:
        background = palette.primary;
        foreground = palette.onPrimary;
        fill = effects.brandGradient;
        glow = palette.primary;
      case AppButtonVariant.tonal:
        background = palette.primaryContainer;
        foreground = palette.onPrimaryContainer;
        fill = AppColorMath.linear(
          <Color>[
            palette.primaryContainer,
            Color.alphaBlend(
              palette.accent.withValues(alpha: 0.12),
              palette.primaryContainer,
            ),
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          steps: 3,
        );
        outline = palette.accent.withValues(alpha: 0.28);
        hoverOutline = palette.accent;
      case AppButtonVariant.outlined:
        background = Colors.transparent;
        foreground = palette.accent;
        outline = palette.inputBorder;
        hoverOutline = palette.accent;
      case AppButtonVariant.text:
        background = Colors.transparent;
        foreground = palette.accent;
      case AppButtonVariant.danger:
        background = palette.danger.main;
        foreground = palette.danger.onMain;
        fill = effects.dangerGradient;
        glow = palette.danger.main;
    }

    final Color shownBackground = tone?.main ?? background;
    final Color shownForeground = tone?.onMain ?? foreground;
    final Gradient? shownFill = status == null
        ? fill
        : switch (status) {
            AppStatus.success => effects.successGradient,
            AppStatus.danger => effects.dangerGradient,
            AppStatus.warning => effects.warningGradient,
            AppStatus.info => effects.infoGradient,
          };
    final Color? shownGlow = tone?.main ?? glow;
    final Color? shownOutline = status == null ? outline : null;

    final flatDisabled = disabled
        ? (isSolid || variant == AppButtonVariant.tonal
              ? palette.surfaceSunken
              : Colors.transparent)
        : shownBackground;
    final effectiveForeground = disabled
        ? palette.textTertiary
        : shownForeground;
    final effectiveOutline = disabled && shownOutline != null
        ? palette.border
        : shownOutline;
    final glowing = !disabled && shownGlow != null;
    final textStyle = context.textStyles.button.copyWith(
      fontSize: _fontSize,
      color: effectiveForeground,
    );
    final iconSize = _fontSize + 5;
    final leading = status != null ? _resultIcon(status) : icon;
    final content = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        if (leading != null) ...<Widget>[
          TweenAnimationBuilder<double>(
            key: ValueKey<IconData>(leading),
            tween: Tween<double>(begin: status == null ? 1 : 0.4, end: 1),
            duration: AppMotion.scaled(context, AppDurations.normal),
            curve: AppCurves.springSnappy,
            builder: (context, value, child) {
              return Transform.scale(scale: value, child: child);
            },
            child: Icon(leading, size: iconSize, color: effectiveForeground),
          ),
          const SizedBox(width: AppSpacing.sm),
        ],
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textStyle,
          ),
        ),
        if (trailingIcon != null) ...<Widget>[
          const SizedBox(width: AppSpacing.sm),
          Icon(trailingIcon, size: iconSize, color: effectiveForeground),
        ],
      ],
    );

    return AppSurface(
      onTap: interactive ? onPressed : null,
      onLongPress: interactive ? onLongPress : null,
      enabled: interactive,
      semanticLabel: semanticLabel ?? label,
      semanticValue: isLoading
          ? AppLocalizations.of(context).text('app.loading')
          : null,
      asControl: true,
      excludeChildSemantics: true,
      minTapSize: const Size(AppSizes.minTapTarget, AppSizes.minTapTarget),
      haptic: isSolid ? AppHaptic.light : AppHaptic.none,
      focusNode: focusNode,
      autofocus: autofocus,
      borderRadius: context.shape.buttonRadius,
      color: flatDisabled,
      gradient: disabled ? null : shownFill,
      borderColor: effectiveOutline,
      hoverBorderColor: status == null ? hoverOutline : null,
      borderGradient: glowing && isSolid
          ? LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: <Color>[
                Colors.white.withValues(alpha: 0.42),
                Colors.white.withValues(alpha: 0.0),
              ],
              stops: const <double>[0, 0.6],
            )
          : null,
      shadows: glowing ? effects.glowShadows(shownGlow) : null,
      hoverShadows: glowing
          ? effects.glowShadows(shownGlow, intensity: 1.5)
          : null,
      overlayColor: effectiveForeground,
      hoverOpacity: isSolid ? 0.08 : 0.07,
      pressOpacity: isSolid ? 0.16 : 0.13,
      lift: glowing ? 1.5 : 0,
      sheen: interactive && isSolid && status == null,
      duration: AppDurations.normal,
      width: expand ? double.infinity : null,
      height: MediaQuery.textScalerOf(
        context,
      ).scale(_height).clamp(_height, _height * 1.5).toDouble(),
      padding: EdgeInsets.symmetric(horizontal: _horizontal),
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          AnimatedOpacity(
            opacity: isLoading ? 0 : 1,
            duration: AppMotion.scaled(context, AppDurations.fast),
            child: Center(widthFactor: expand ? null : 1, child: content),
          ),
          if (isLoading) AppSpinner(color: effectiveForeground),
        ],
      ),
    );
  }
}
