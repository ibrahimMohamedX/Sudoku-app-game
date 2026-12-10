import 'package:flutter/material.dart';

import '../../theme/app_motion.dart';
import '../widgets/app_surface.dart';

class AppPressable extends StatelessWidget {
  const AppPressable({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.borderRadius,
    this.enabled = true,
    this.semanticLabel,
    this.pressedScale = AppMotion.pressedScale,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final BorderRadius? borderRadius;
  final bool enabled;
  final String? semanticLabel;
  final double pressedScale;

  @override
  Widget build(BuildContext context) {
    return AppSurface(
      onTap: onTap,
      onLongPress: onLongPress,
      enabled: enabled,
      borderRadius: borderRadius ?? BorderRadius.zero,
      semanticLabel: semanticLabel,
      excludeChildSemantics: semanticLabel != null,
      pressedScale: pressedScale,
      clip: false,
      child: child,
    );
  }
}
