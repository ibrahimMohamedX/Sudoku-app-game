import 'package:flutter/material.dart';

import '../../theme/theme.dart';
import 'app_surface.dart';

enum AppIconButtonVariant { plain, filled, tonal, outlined }

class AppIconButton extends StatelessWidget {
  const AppIconButton({
    super.key,
    required this.icon,
    this.onPressed,
    this.variant = AppIconButtonVariant.plain,
    this.size = AppSizes.controlMd,
    this.tooltip,
    this.badge,
    this.selected = false,
    this.focusNode,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final AppIconButtonVariant variant;
  final double size;
  final String? tooltip;
  final Widget? badge;
  final bool selected;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final disabled = onPressed == null;
    Color background = Colors.transparent;
    Color foreground = palette.textSecondary;
    Color? outline;
    switch (variant) {
      case AppIconButtonVariant.plain:
        foreground = selected ? palette.accent : palette.textSecondary;
        background = selected ? palette.primaryContainer : Colors.transparent;
      case AppIconButtonVariant.filled:
        background = palette.primary;
        foreground = palette.onPrimary;
      case AppIconButtonVariant.tonal:
        background = palette.primaryContainer;
        foreground = palette.onPrimaryContainer;
      case AppIconButtonVariant.outlined:
        outline = palette.inputBorder;
        foreground = palette.textPrimary;
    }
    if (disabled) {
      foreground = palette.textTertiary;
      if (variant == AppIconButtonVariant.filled ||
          variant == AppIconButtonVariant.tonal) {
        background = palette.surfaceSunken;
      }
    }
    Widget result = AppSurface(
      onTap: onPressed,
      enabled: !disabled,
      semanticLabel: tooltip,
      asControl: true,
      excludeChildSemantics: true,
      minTapSize: const Size(AppSizes.minTapTarget, AppSizes.minTapTarget),
      focusNode: focusNode,
      selected: variant == AppIconButtonVariant.plain ? selected : null,
      borderRadius: context.shape.buttonRadius,
      color: background,
      borderColor: outline,
      overlayColor: foreground,
      width: size,
      height: size,
      child: Center(
        child: Icon(icon, size: AppSizes.iconMd, color: foreground),
      ),
    );
    final extra = badge;
    if (extra != null) {
      result = Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          result,
          PositionedDirectional(top: 6, end: 6, child: extra),
        ],
      );
    }
    if (tooltip != null) {
      result = Tooltip(message: tooltip, child: result);
    }
    return result;
  }
}
