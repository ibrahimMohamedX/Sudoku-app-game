import 'package:flutter/material.dart';

import '../../theme/app_durations.dart';
import '../../theme/app_motion.dart';

class AppStateSwitcher extends StatelessWidget {
  const AppStateSwitcher({super.key, required this.child, this.duration});

  final Widget child;
  final Duration? duration;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: AppMotion.scaled(context, duration ?? AppDurations.normal),
      switchInCurve: AppCurves.enter,
      switchOutCurve: AppCurves.exit,
      transitionBuilder: (child, animation) {
        return FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.98, end: 1).animate(animation),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}
