import 'package:flutter/material.dart';

import '../../theme/app_durations.dart';
import '../../theme/app_motion.dart';

class AppExpandable extends StatelessWidget {
  const AppExpandable({
    super.key,
    required this.expanded,
    required this.child,
    this.duration,
  });

  final bool expanded;
  final Widget child;
  final Duration? duration;

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: AnimatedAlign(
        alignment: AlignmentDirectional.topStart,
        heightFactor: expanded ? 1 : 0,
        duration: AppMotion.scaled(context, duration ?? AppDurations.normal),
        curve: AppCurves.standard,
        child: ExcludeSemantics(
          excluding: !expanded,
          child: IgnorePointer(ignoring: !expanded, child: child),
        ),
      ),
    );
  }
}
