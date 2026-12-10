import 'package:flutter/material.dart';

import '../../theme/theme.dart';
import '../animations/app_pressable.dart';

class MainIconAppbar extends StatelessWidget {
  const MainIconAppbar({
    super.key,
    this.onTap,
    this.iconWidget,
    this.icon,
    this.showDot = false,
    this.semanticLabel,
  });

  final void Function()? onTap;
  final Widget? iconWidget;
  final IconData? icon;
  final bool showDot;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AppPressable(
      onTap: onTap,
      semanticLabel: semanticLabel,
      borderRadius: context.shape.smallRadius,
      child: Stack(
        children: <Widget>[
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: palette.surface,
              border: Border.all(color: palette.border),
              borderRadius: context.shape.smallRadius,
              boxShadow: palette.shadowLow,
            ),
            child: Center(
              child:
                  iconWidget ??
                  Icon(icon, color: palette.accent, size: AppSizes.iconMd + 4),
            ),
          ),
          Positioned(
            top: 10,
            right: 10,
            child: AnimatedScale(
              scale: showDot ? 1 : 0,
              duration: AppDurations.fast,
              curve: AppCurves.spring,
              child: CircleAvatar(
                radius: 4,
                backgroundColor: palette.danger.main,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
